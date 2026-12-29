import AppKit

/// Tracks original locations for items trashed by Arbor (enabling Put Back across restarts)
/// and provides Empty Trash and Trash status checks. `originals` is guarded by `lock`; the empty-state
/// cache is touched on the main thread only, so sharing the service across threads is safe.
final class TrashService: @unchecked Sendable {
    static let shared = TrashService()

    private let defaultsKey = "ArborTrashOriginals"
    private let orderKey = "ArborTrashOriginalsOrder"
    private let lock = NSLock()
    private var originals: [String: String]
    /// The keys of `originals`, oldest first, so the oldest records are the ones dropped.
    private var order: [String]

    /// Records kept for Put Back; above `recordLimit` the oldest are dropped down to `recordsKept`.
    static let recordLimit = 2000
    static let recordsKept = 1500

    private init() {
        originals = (UserDefaults.standard.dictionary(forKey: defaultsKey) as? [String: String]) ?? [:]
        let saved = UserDefaults.standard.stringArray(forKey: orderKey) ?? []
        order = Self.reconciledOrder(saved, keys: originals.keys)
    }

    /// `saved` without keys that are gone, then any key it lacks (records from before the order was
    /// kept) in front, as the oldest.
    static func reconciledOrder(_ saved: [String], keys: Dictionary<String, String>.Keys) -> [String] {
        var seen = Set<String>()
        let known = saved.filter { keys.contains($0) && seen.insert($0).inserted }
        return keys.filter { !seen.contains($0) }.sorted() + known
    }

    /// How many of the oldest records to drop so at most `kept` remain once there are more than `limit`.
    static func oldestToDrop(count: Int, limit: Int = recordLimit, kept: Int = recordsKept) -> Int {
        count > limit ? count - kept : 0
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
        for name in [Notification.Name.arborTrashChanged, .arborVolumesChanged, .arborAccessChanged, NSApplication.didBecomeActiveNotification] {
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
            // A Trash Arbor may not read (without Full Disk Access) counts as not empty, so Empty Trash
            // stays available and can explain what's needed.
            let empty = folders.allSatisfy { Self.contents(of: $0) == .empty }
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

    enum Contents: Equatable { case empty, items, unreadable }

    /// Stops at the first real item instead of listing a Trash that may hold thousands. A folder that
    /// isn't there is empty; one Arbor isn't allowed to read is `unreadable`.
    static func contents(of folder: URL) -> Contents {
        guard let dir = opendir(folder.path) else {
            return errno == EPERM || errno == EACCES ? .unreadable : .empty
        }
        defer { closedir(dir) }
        while let entry = readdir(dir) {
            let name = withUnsafeBytes(of: entry.pointee.d_name) { raw in
                String(decoding: raw.prefix(Int(entry.pointee.d_namlen)), as: UTF8.self)
            }
            if ![".", "..", ".DS_Store", ".localized"].contains(name) { return .items }
        }
        return .empty
    }

    static func isEmptyFolder(_ folder: URL) -> Bool { contents(of: folder) == .empty }

    /// Remembers where trashed items originally lived so Put Back can restore them. Called once per
    /// operation and saved once, so trashing thousands of items doesn't rewrite the list per item.
    func record(_ pairs: [(original: URL, trashURL: URL)]) {
        guard !pairs.isEmpty else { return }
        // Lexical keys: these run on the main thread per item and must not touch the disk.
        let keyed = pairs.map { ($0.trashURL.lexicalPathKey, $0.original.lexicalPathKey) }
        lock.withLock {
            for (trash, original) in keyed {
                if originals.updateValue(original, forKey: trash) != nil, let index = order.firstIndex(of: trash) {
                    order.remove(at: index)
                }
                order.append(trash)
            }
            let drop = Self.oldestToDrop(count: order.count)
            if drop > 0 {
                order.prefix(drop).forEach { originals.removeValue(forKey: $0) }
                order.removeFirst(drop)
            }
            save()
        }
    }

    func originalURL(for trashedURL: URL) -> URL? {
        let key = trashedURL.lexicalPathKey
        return lock.withLock {
            originals[key].map { URL(fileURLWithPath: $0) }
        }
    }

    func forget(_ trashedURLs: [URL]) {
        guard !trashedURLs.isEmpty else { return }
        let keys = Set(trashedURLs.map(\.lexicalPathKey))
        lock.withLock {
            var removed = false
            for key in keys where originals.removeValue(forKey: key) != nil { removed = true }
            guard removed else { return }
            order.removeAll { keys.contains($0) }
            save()
        }
    }

    /// Call with `lock` held.
    private func save() {
        UserDefaults.standard.set(originals, forKey: defaultsKey)
        UserDefaults.standard.set(order, forKey: orderKey)
    }

    func clearHistory() {
        lock.withLock {
            originals.removeAll()
            order.removeAll()
            UserDefaults.standard.removeObject(forKey: defaultsKey)
            UserDefaults.standard.removeObject(forKey: orderKey)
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

    /// App Store edition: why the Trash can't be shown, and what to do instead. No permission changes it.
    static var privateTrashExplanation: String {
        String(localized: "macOS keeps the Trash private from App Store apps. You can still delete items in Arbor and undo that. To see, restore or erase deleted items, open the Trash in Finder.")
    }

    /// Shows the Trash in Finder. A sandboxed app can't open the folder itself (macOS refuses, or shows the
    /// home folder), but it can point at a file in it: the one where Finder keeps the Trash's view settings.
    func openInFinder() {
        let settings = trashURL.appendingPathComponent(".DS_Store")
        let target = FileManager.default.fileExists(atPath: settings.path) ? settings : trashURL
        NSWorkspace.shared.activateFileViewerSelecting([target])
    }

    /// Confirms and permanently deletes all items in the Trash on every drive. The Trash folders are
    /// listed in the background first (a sleeping disk or a Trash of 50,000 items mustn't freeze the app).
    @MainActor
    func emptyTrash(window: NSWindow?, confirm: Bool = true, completion: (() -> Void)? = nil) {
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let folders = trashFolders
            var items: [URL] = []
            var unreadable = false
            for folder in folders {
                do {
                    items += try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: [])
                        .filter { $0.lastPathComponent != ".DS_Store" && $0.lastPathComponent != ".localized" }
                } catch {
                    if Self.isPermissionError(error) { unreadable = true }
                }
            }
            DispatchQueue.main.async { [self] in
                MainActor.assumeIsolated {
                    if items.isEmpty, unreadable {
                        if Edition.isAppStore {
                            let alert = NSAlert()
                            alert.messageText = String(localized: "Arbor isn't allowed to read the Trash.")
                            alert.informativeText = Self.privateTrashExplanation
                            alert.addButton(withTitle: String(localized: "Open in Finder"))
                            alert.addButton(withTitle: String(localized: "Cancel"))
                            if alert.runModal() == .alertFirstButtonReturn { openInFinder() }
                            completion?()
                            return
                        }
                        FileOperationService.shared.showAlert(
                            message: String(localized: "Arbor isn't allowed to read the Trash."),
                            info: String(localized: "You don't currently have permission to access this folder.\n\nTo open it, give Arbor access in System Settings › Privacy & Security › Files and Folders (or Full Disk Access)."),
                            window: window)
                        completion?()
                        return
                    }
                    erase(items, from: folders, window: window, confirm: confirm, completion: completion)
                }
            }
        }
    }

    private static func isPermissionError(_ error: Error) -> Bool {
        let nsError = error as NSError
        if nsError.domain == NSCocoaErrorDomain, nsError.code == NSFileReadNoPermissionError { return true }
        let posix = (nsError.userInfo[NSUnderlyingErrorKey] as? NSError) ?? nsError
        return posix.domain == NSPOSIXErrorDomain && (posix.code == Int(EPERM) || posix.code == Int(EACCES))
    }

    @MainActor
    private func erase(_ items: [URL], from folders: [URL], window: NSWindow?, confirm: Bool, completion: (() -> Void)?) {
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
