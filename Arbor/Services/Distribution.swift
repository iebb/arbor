import AppKit
#if canImport(Sparkle) && !APPSTORE
import Sparkle
#endif

/// The two ways Arbor ships: the notarized download (every feature, Sparkle updates) and the
/// sandboxed Mac App Store build (compiled with `APPSTORE`).
enum Edition {
    #if APPSTORE
    static let isAppStore = true
    #else
    static let isAppStore = false
    #endif

    /// The store build can't make itself the default folder viewer or update itself.
    static var canSetDefaultFolderViewer: Bool { !isAppStore }
}

// MARK: - Mac App Store: folder access

/// A sandboxed app can only see what the user hands it. Arbor asks for a folder when the user opens it or
/// changes something in it, never up front and never for the whole disk (App Review guideline 2.4.5), and
/// keeps that access, which covers everything inside the folder, in a security-scoped bookmark.
enum SandboxAccess {
    private static let bookmarksKey = "SandboxBookmarks"
    private static var active: [URL] = []
    /// Saved access that couldn't be used yet, normally because its drive isn't connected.
    private static var waiting: [Data] = []
    /// Folders macOS keeps closed even though the user allowed one around them twice (see `requestAccess`).
    private static var unreachable: Set<String> = []

    static var grantedLocations: [URL] { active }

    /// Restores access granted in earlier sessions. Call at launch.
    static func restore() {
        guard Edition.isAppStore else { return }
        use(UserDefaults.standard.array(forKey: bookmarksKey) as? [Data] ?? [])
    }

    /// A drive was connected: use the access saved for it. Returns true if there was some.
    @discardableResult
    static func restoreWaiting() -> Bool {
        guard Edition.isAppStore, !waiting.isEmpty else { return false }
        let before = active.count
        use(UserDefaults.standard.array(forKey: bookmarksKey) as? [Data] ?? [], only: Set(waiting))
        return active.count > before
    }

    private static func use(_ stored: [Data], only wanted: Set<Data>? = nil) {
        let result = restored(stored, only: wanted, open: open)
        active += result.opened
        waiting = result.waiting
        UserDefaults.standard.set(result.saved, forKey: bookmarksKey)
    }

    /// Opens each saved bookmark (all, or those in `wanted`). One that can't be opened now stays saved:
    /// dropping it would make the user grant the same drive again after starting Arbor without it.
    static func restored(_ stored: [Data], only wanted: Set<Data>? = nil, open: (Data) -> (url: URL, data: Data)?)
        -> (opened: [URL], saved: [Data], waiting: [Data]) {
        var opened: [URL] = [], saved: [Data] = [], waiting: [Data] = []
        for data in stored {
            if let wanted, !wanted.contains(data) {
                saved.append(data)
            } else if let result = open(data) {
                opened.append(result.url)
                saved.append(result.data)
            } else {
                saved.append(data)
                waiting.append(data)
            }
        }
        return (opened, saved, waiting)
    }

    /// The location of a saved bookmark, with access started, and the bookmark to keep (renewed when macOS
    /// asks for it). Never mounts anything: a bookmark would otherwise reconnect a share or an ejected disk image.
    private static func open(_ data: Data) -> (url: URL, data: Data)? {
        var stale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: [.withSecurityScope, .withoutMounting, .withoutUI], relativeTo: nil, bookmarkDataIsStale: &stale),
              url.startAccessingSecurityScopedResource() else { return nil }
        let renewed = stale ? try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil) : nil
        return (url, renewed ?? data)
    }

    /// Whether the sandbox keeps Arbor from listing `folder`. The sandbox answers EPERM; a folder that is
    /// gone or closed to this user answers something else, and asking for it wouldn't help.
    static func isBlocked(_ folder: URL) -> Bool {
        Edition.isAppStore && access(folder.path, R_OK) != 0 && errno == EPERM
    }

    /// Whether to offer access to `folder`: only when that is what stands in the way of what the user is
    /// doing. The startup disk never is, as its top level can be listed without asking and nobody may write
    /// there. A folder that was already chosen itself isn't asked for again. Outside the user's own places
    /// (home, /Users/Shared, other drives), a folder is offered only if macOS would then allow the action:
    /// an administrator can add to /Applications, but asking for /Library would change nothing. The Trash
    /// can't be chosen at all: macOS opens the panel at the home folder instead, and allowing that doesn't help.
    static func mayRequest(_ folder: URL, toWrite: Bool = false, granted: [URL] = grantedLocations, home: URL = FileManager.default.realHomeDirectory) -> Bool {
        // The startup disk is also listed in /Volumes, as a link to "/".
        let key = folder.resolvingSymlinksInPath().lexicalPathKey
        guard !folder.pathComponents.contains(where: { $0 == ".Trash" || $0 == ".Trashes" }),
              !unreachable.contains(folder.lexicalPathKey) else { return false }
        guard key != "/", !granted.contains(where: { $0.lexicalPathKey == folder.lexicalPathKey }) else { return false }
        if key.hasPrefix("/Volumes/") || isCovered(folder, by: [home, URL(fileURLWithPath: "/Users/Shared")]) { return true }
        var info = stat()
        guard stat(folder.path, &info) == 0 else { return false }
        var groups = [gid_t](repeating: 0, count: Int(NGROUPS_MAX))
        let count = getgroups(Int32(groups.count), &groups)
        groups = Array(groups.prefix(Int(max(0, count))))
        return allows(mode: info.st_mode, owner: info.st_uid, group: info.st_gid, toWrite: toWrite, user: getuid(), groups: groups)
    }

    /// Whether a folder's ordinary permissions let `user` list it, or change what's in it.
    static func allows(mode: mode_t, owner: uid_t, group: gid_t, toWrite: Bool, user: uid_t, groups: [gid_t]) -> Bool {
        let bits = user == owner ? mode >> 6 : groups.contains(group) ? mode >> 3 : mode
        let needed: mode_t = toWrite ? 0o3 : 0o5
        return bits & needed == needed
    }

    /// Asks for access to `folder` (nil: any folder the user likes) with an open panel that starts there, so
    /// a single click allows it. Returns the folder that was chosen, which may be a different one: the user
    /// can pick another, and macOS opens the panel elsewhere when it protects `folder`. Arbor then says which
    /// folder it is and saves it only if the user agrees.
    ///
    /// Call this only in answer to something the user did with that folder, never at launch.
    @discardableResult
    static func requestAccess(to folder: URL?) -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = folder ?? FileManager.default.realHomeDirectory
        panel.prompt = String(localized: "Grant Access")
        if let folder {
            panel.showsHiddenFiles = folder.pathComponents.contains { $0.hasPrefix(".") }
            panel.message = String(localized: "Click Grant Access to let Arbor use “\(Location.displayName(of: folder))”. Arbor remembers your choice.")
        } else {
            panel.message = String(localized: "Choose a folder for Arbor to use. Arbor remembers your choice.")
        }
        guard panel.runModal() == .OK, let url = panel.url, confirm(url, insteadOf: folder) else { return nil }
        if active.contains(where: { $0.lexicalPathKey == url.lexicalPathKey }) {
            // Allowed before, so choosing it again changed nothing: don't offer `folder` over and over.
            if let folder, isBlocked(folder), isCovered(folder, by: [url]) { unreachable.insert(folder.lexicalPathKey) }
            NotificationCenter.default.post(name: .arborAccessChanged, object: nil)
            return url
        }
        guard let data = try? url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil),
              url.startAccessingSecurityScopedResource() else { return nil }
        active.append(url)
        var stored = UserDefaults.standard.array(forKey: bookmarksKey) as? [Data] ?? []
        stored.append(data)
        UserDefaults.standard.set(stored, forKey: bookmarksKey)
        NotificationCenter.default.post(name: .arborAccessChanged, object: nil)
        return url
    }

    /// Whether the user chose another folder than the one Arbor asked for.
    static func isDifferent(_ chosen: URL, from wanted: URL?) -> Bool {
        guard let wanted else { return false }
        return !chosen.refersToSameFile(as: wanted)
    }

    private static func confirm(_ chosen: URL, insteadOf wanted: URL?) -> Bool {
        guard let wanted, isDifferent(chosen, from: wanted) else { return true }
        let name = Location.displayName(of: chosen)
        let alert = NSAlert()
        alert.messageText = String(localized: "You chose “\(name)”, not “\(Location.displayName(of: wanted))”.")
        alert.informativeText = String(localized: "Do you want to let Arbor use “\(name)” and everything inside it?")
        // No default button: a second Return (the first closed the panel) mustn't allow a wider folder.
        alert.addButton(withTitle: String(localized: "Grant Access")).keyEquivalent = ""
        alert.addButton(withTitle: String(localized: "Cancel")).keyEquivalent = "\u{1b}"
        return alert.runModal() == .alertFirstButtonReturn
    }

    /// Whether `folder` is one of `granted` or inside one, from the paths alone.
    static func isCovered(_ folder: URL, by granted: [URL]) -> Bool {
        let key = folder.lexicalPathKey
        return granted.contains { root in
            let base = root.lexicalPathKey
            return key == base || key.hasPrefix(base == "/" ? "/" : base + "/")
        }
    }

    /// Whether the sandbox keeps Arbor from changing `url`. Inside an allowed folder, EPERM means the item
    /// is locked, and asking for access wouldn't help.
    static func isWriteBlocked(_ url: URL) -> Bool {
        Edition.isAppStore && access(url.path, W_OK) != 0 && errno == EPERM && !isCovered(url, by: active)
    }

    /// Asks for `folder` if the sandbox keeps Arbor from changing what's in it. Returns false if the user
    /// didn't allow it, so whatever was about to happen shouldn't start.
    static func ensureAccess(toChange folder: URL) -> Bool {
        guard Edition.isAppStore else { return true }
        let target = nearestExisting(folder)
        guard isWriteBlocked(target), mayRequest(target, toWrite: true) else { return true }
        guard let chosen = requestAccess(to: target) else { return false }
        return target.isSameItem(as: chosen) || target.isWithin(chosen)
    }

    /// The same for everything `ops` change, one question per folder.
    static func ensureAccess(for ops: [FileOp]) -> Bool {
        guard Edition.isAppStore else { return true }
        var free = Set<String>()
        for (folder, item) in foldersChanged(by: ops) where !free.contains(folder.lexicalPathKey) {
            // An item dragged in or pasted from another app comes with access of its own.
            if let item, isWriteBlocked(nearestExisting(folder)), !isWriteBlocked(item) { continue }
            guard ensureAccess(toChange: folder) else { return false }
            free.insert(folder.lexicalPathKey)
        }
        return true
    }

    /// The folders `ops` add something to, take something from or write in. `item` is the item taken, when
    /// access to that item alone is enough.
    static func foldersChanged(by ops: [FileOp]) -> [(folder: URL, item: URL?)] {
        ops.flatMap { op -> [(folder: URL, item: URL?)] in
            switch op {
            case .copy(_, let to), .createFolder(let to), .createFile(let to), .rotate(let to, _): return [(to.parentFolder, nil)]
            case let .move(from, to): return [(from.parentFolder, from), (to.parentFolder, nil)]
            case .trash(let url), .remove(let url), .removeEmptyFolder(let url): return [(url.parentFolder, url)]
            }
        }
    }

    /// `folder`, or the closest folder above it that exists (Undo and Put Back recreate missing folders).
    static func nearestExisting(_ folder: URL) -> URL {
        var current = folder
        while current.lexicalPathKey != "/", !FileManager.default.fileExists(atPath: current.path) { current = current.parentFolder }
        return current
    }
}

// MARK: - Download: Sparkle updates

/// Sparkle runs only in the download build, and only when the build has an update-signing public key
/// (`SPARKLE_PUBLIC_KEY`), so unsigned local builds never nag about updates.
final class Updater: NSObject {
    static let shared = Updater()

    #if canImport(Sparkle) && !APPSTORE
    private var controller: SPUStandardUpdaterController?
    #endif

    var isAvailable: Bool {
        #if canImport(Sparkle) && !APPSTORE
        return controller != nil
        #else
        return false
        #endif
    }

    func start() {
        #if canImport(Sparkle) && !APPSTORE
        let key = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String ?? ""
        guard !key.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
        #endif
    }

    @objc func checkForUpdates(_ sender: Any?) {
        #if canImport(Sparkle) && !APPSTORE
        controller?.checkForUpdates(sender)
        #endif
    }
}
