import AppKit

/// Tracks original locations for items trashed by Arbor (enabling Put Back across restarts)
/// and provides Empty Trash and Trash status checks. `originals` is guarded by `lock`; the empty-state
/// cache is touched on the main thread only, so sharing the service across threads is safe.
final class TrashService: @unchecked Sendable {
    static let shared = TrashService()

    private let defaultsKey = "ArborTrashOriginals"
    private let lock = NSLock()
    private var originals: [String: String]

    private init() {
        originals = (UserDefaults.standard.dictionary(forKey: defaultsKey) as? [String: String]) ?? [:]
    }

    var trashURL: URL { FileManager.default.userTrashURL }

    /// Every Trash folder, like Explorer's Recycle Bin covering all drives: ~/.Trash first, then
    /// `.Trashes/<uid>` on each mounted local drive that has one (items deleted from that drive go there).
    /// Uses the cached drive list; network shares are skipped so a dead server can't stall this.
    var trashFolders: [URL] {
        var folders = [trashURL]
        for volume in VolumeService.mountedVolumes() where !volume.isRoot && !volume.isNetwork {
            let folder = URL(fileURLWithPath: volume.url.lexicalPathKey + FileManager.volumeTrashSuffix, isDirectory: true)
            if FileManager.default.fileExists(atPath: folder.path) { folders.append(folder) }
        }
        return folders
    }

    /// Whether every Trash is empty, as last checked in the background. Menu validation and the tree's
    /// Trash icon read this, so they never wait on a drive (a sleeping USB disk would spin up).
    /// Main thread only, like `knownTrashFolders`.
    private(set) var isEmpty = true
    /// `trashFolders` as of the last background check: what the Trash view lists and watches.
    private(set) var knownTrashFolders: [URL] = []
    private var isRefreshing = false
    private var refreshAgain = false
    private var observers: [NSObjectProtocol] = []
    private let watcher = DirectoryWatcher()

    /// Starts keeping `isEmpty` current: at launch, when Arbor or another app (through the Trash
    /// folders' watcher) changes a Trash, when drives come and go, and when Arbor becomes active.
    @MainActor
    func startMonitoring() {
        guard observers.isEmpty else { return }
        knownTrashFolders = [trashURL]
        watcher.onChange = { [weak self] in self?.refreshEmptyState() }
        let center = NotificationCenter.default
        for name in [Notification.Name.arborTrashChanged, .arborVolumesChanged, NSApplication.didBecomeActiveNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                guard let self, note.object as AnyObject? !== self else { return }
                self.refreshEmptyState()
            })
        }
        refreshEmptyState()
    }

    /// Re-checks in the background; posts `.arborTrashChanged` when the answer or the folder list changed.
    func refreshEmptyState() {
        guard !isRefreshing else { refreshAgain = true; return }
        isRefreshing = true
        DispatchQueue.global(qos: .utility).async { [self] in
            let folders = trashFolders
            let empty = folders.allSatisfy(Self.isEmptyFolder)
            DispatchQueue.main.async { [self] in
                isRefreshing = false
                let changed = empty != isEmpty || folders != knownTrashFolders
                if folders != knownTrashFolders { watcher.watch(folders) }
                isEmpty = empty
                knownTrashFolders = folders
                if changed { NotificationCenter.default.post(name: .arborTrashChanged, object: self) }
                if refreshAgain {
                    refreshAgain = false
                    refreshEmptyState()
                }
            }
        }
    }

    /// Stops at the first real item instead of listing a Trash that may hold thousands.
    private static func isEmptyFolder(_ folder: URL) -> Bool {
        guard let dir = opendir(folder.path) else { return true }
        defer { closedir(dir) }
        while let entry = readdir(dir) {
            let name = withUnsafeBytes(of: entry.pointee.d_name) { raw in
                String(decoding: raw.prefix(Int(entry.pointee.d_namlen)), as: UTF8.self)
            }
            if ![".", "..", ".DS_Store", ".localized"].contains(name) { return false }
        }
        return true
    }

    /// Remembers where a trashed item originally lived so Put Back can restore it.
    func record(original: URL, trashURL: URL) {
        lock.withLock {
            originals[trashURL.pathKey] = original.pathKey
            if originals.count > 2000 {
                let keysToDrop = Array(originals.keys.prefix(originals.count - 1500))
                keysToDrop.forEach { originals.removeValue(forKey: $0) }
            }
            UserDefaults.standard.set(originals, forKey: defaultsKey)
        }
    }

    func originalURL(for trashedURL: URL) -> URL? {
        lock.withLock {
            originals[trashedURL.pathKey].map { URL(fileURLWithPath: $0) }
        }
    }

    func forget(_ trashedURLs: [URL]) {
        lock.withLock {
            for url in trashedURLs { originals.removeValue(forKey: url.pathKey) }
            UserDefaults.standard.set(originals, forKey: defaultsKey)
        }
    }

    func clearHistory() {
        lock.withLock {
            originals.removeAll()
            UserDefaults.standard.removeObject(forKey: defaultsKey)
        }
    }

    /// Restores trashed items back to their original folders (or lets the user pick a folder if unknown).
    @MainActor
    func putBack(_ urls: [URL], window: NSWindow?, completion: (() -> Void)? = nil) {
        guard !urls.isEmpty else { return }
        var knownByParent: [String: (folder: URL, items: [URL])] = [:]
        var unknown: [URL] = []
        // The Trash renames an item when the name is taken there ("report 10.32.15.docx"); Put Back
        // restores the name it had before it was deleted.
        var originalNames: [String: String] = [:]

        for url in urls {
            if let orig = originalURL(for: url) {
                originalNames[url.pathKey] = orig.lastPathComponent
                let parent = orig.parentFolder
                var entry = knownByParent[parent.pathKey] ?? (parent, [])
                entry.items.append(url)
                knownByParent[parent.pathKey] = entry
            } else {
                unknown.append(url)
            }
        }

        if !unknown.isEmpty {
            let panel = NSOpenPanel()
            panel.canChooseFiles = false
            panel.canChooseDirectories = true
            panel.canCreateDirectories = true
            panel.allowsMultipleSelection = false
            panel.prompt = String(localized: "Restore")
            panel.message = String(localized: "Choose a destination folder to restore the selected items.")
            panel.directoryURL = FileManager.default.userFolderURL(.desktopDirectory) ?? FileManager.default.realHomeDirectory
            if panel.runModal() == .OK, let chosen = panel.url {
                let folder = chosen.normalizedFolder
                var entry = knownByParent[folder.pathKey] ?? (folder, [])
                entry.items.append(contentsOf: unknown)
                knownByParent[folder.pathKey] = entry
            }
        }

        guard !knownByParent.isEmpty else { return }
        let groups = Array(knownByParent.values)
        var remaining = groups.count
        for group in groups {
            let folder = group.folder
            if !FileManager.default.fileExists(atPath: folder.path) {
                try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            }
            FileOperationService.shared.transfer(group.items, to: folder, move: true, destinationNames: originalNames, window: window) { [weak self] _ in
                // Forget only what actually left the Trash; skipped, cancelled or failed items keep
                // their original location so Put Back still works for them later.
                self?.forget(group.items.filter { !FileManager.default.fileExists(atPath: $0.path) })
                NotificationCenter.default.post(name: .arborTrashChanged, object: nil)
                remaining -= 1
                if remaining == 0 { completion?() }
            }
        }
    }

    /// Confirms and permanently deletes all items in the Trash on every drive.
    @MainActor
    func emptyTrash(window: NSWindow?, confirm: Bool = true, completion: (() -> Void)? = nil) {
        let folders = trashFolders
        let items = folders.flatMap { folder in
            ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: [])) ?? [])
                .filter { $0.lastPathComponent != ".DS_Store" && $0.lastPathComponent != ".localized" }
        }

        guard !items.isEmpty else {
            completion?()
            return
        }

        if confirm {
            let alert = NSAlert()
            alert.messageText = String(localized: "Are you sure you want to permanently erase the items in the Trash?")
            alert.informativeText = String(localized: "You can't undo this action.")
            alert.alertStyle = .warning
            alert.addButton(withTitle: String(localized: "Empty Trash"))
            alert.addButton(withTitle: String(localized: "Cancel"))
            guard alert.runModal() == .alertFirstButtonReturn else { return }
        }

        // A locked or in-use item doesn't stop the rest from being erased; failures are listed together.
        FileOperationService.shared.run(
            items.map { .remove($0) },
            actionName: String(localized: "Empty Trash"),
            progressTitle: String(localized: "Emptying the Trash…"),
            window: window,
            continueOnError: true
        ) { [weak self] _, _ in
            // Items that couldn't be erased keep their Put Back location.
            self?.forget(items.filter { !FileManager.default.fileExists(atPath: $0.path) })
            NotificationCenter.default.post(name: .arborFoldersChanged, object: nil, userInfo: ["folders": folders])
            NotificationCenter.default.post(name: .arborTrashChanged, object: nil)
            completion?()
        }
    }
}
