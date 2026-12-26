import Foundation

/// Where a browser tab is pointed: a folder, the "This Mac" overview, an archive, or a search.
enum Location: Hashable {
    case thisMac
    case folder(URL)
    case archive(url: URL, innerPath: String)
    case search(root: URL, query: String)

    var folderURL: URL? {
        if case .folder(let url) = self { return url }
        return nil
    }

    /// The folder that scopes this location (the folder itself, the archive's parent, or the search root).
    var scopeURL: URL? {
        switch self {
        case .thisMac: return nil
        case .folder(let url): return url
        case .archive(let url, _): return url.parentFolder
        case .search(let root, _): return root
        }
    }

    var isSearch: Bool {
        if case .search = self { return true }
        return false
    }

    var isArchive: Bool {
        if case .archive = self { return true }
        return false
    }

    var isThisMac: Bool { self == .thisMac }
    var isTrash: Bool { folderURL?.isTrashFolder ?? false }

    /// Folder URLs in one canonical form, so `==` and history work reliably.
    var normalized: Location {
        switch self {
        case .thisMac: return .thisMac
        case .folder(let url): return .folder(url.normalizedFolder)
        case .archive(let url, let inner): return .archive(url: url.standardizedFileURL, innerPath: ArchiveService.normalizeInnerPath(inner))
        case .search(let root, let query): return .search(root: root.normalizedFolder, query: query)
        }
    }

    var title: String {
        switch self {
        case .thisMac: return String(localized: "This Mac")
        case .folder(let url): return Location.displayName(of: url)
        case .archive(let url, let inner):
            if inner.isEmpty { return url.lastPathComponent }
            return (inner as NSString).lastPathComponent
        case .search(let root, let query): return String(localized: "\(query) - Search Results in \(Location.displayName(of: root))")
        }
    }

    /// The text shown when the address bar switches to edit mode.
    var editablePath: String {
        switch self {
        case .thisMac: return String(localized: "This Mac")
        case .folder(let url): return url.pathKey
        case .archive(let url, let inner): return inner.isEmpty ? url.pathKey : "\(url.pathKey)/\(inner)"
        case .search(let root, _): return root.pathKey
        }
    }

    static func displayName(of url: URL) -> String {
        if url.isTrashFolder { return String(localized: "Trash") }
        #if DEBUG
        if let redacted = DemoRedactor.displayName(of: url) { return redacted }
        #endif
        return FileManager.default.displayName(atPath: url.path)
    }

    static var home: Location { .folder(FileManager.default.realHomeDirectory.normalizedFolder) }
    static var trash: Location { .folder(FileManager.default.userTrashURL) }
}

#if DEBUG
/// Redacts personal usernames, external drive names, and demo paths during automated screenshot capture.
enum DemoRedactor {
    static var enabled = false
    static var demoRoot: URL?

    static func displayName(of url: URL) -> String? {
        guard enabled else { return nil }
        if url.isSameItem(as: FileManager.default.realHomeDirectory) { return "Alex" }
        if url.pathKey.hasPrefix("/Volumes/"), url.isVolumeRoot { return String(localized: "External SSD") }
        return nil
    }

    static func redactPath(_ path: String) -> String {
        guard enabled else { return path }
        var result = path
        if let demoRoot {
            let rootKey = demoRoot.pathKey
            if result == rootKey || result.hasPrefix(rootKey + "/") {
                result = "/Users/alex/Workspace" + result.dropFirst(rootKey.count)
            }
            let privateKey = "/private" + rootKey
            if result == privateKey || result.hasPrefix(privateKey + "/") {
                result = "/Users/alex/Workspace" + result.dropFirst(privateKey.count)
            }
        }
        let user = NSUserName()
        if !user.isEmpty {
            result = result.replacingOccurrences(of: "/Users/\(user)", with: "/Users/alex")
        }
        return result
    }
}
#endif

extension URL {
    /// A canonical path string for comparing file URLs (no trailing slash, `.`/`..` resolved).
    var pathKey: String { standardizedFileURL.path }

    /// A canonical directory URL (always has the trailing slash).
    var normalizedFolder: URL { URL(fileURLWithPath: standardizedFileURL.path, isDirectory: true) }

    var parentFolder: URL { deletingLastPathComponent().normalizedFolder }

    /// True when `self` is strictly inside `ancestor`.
    func isDescendant(of ancestor: URL) -> Bool {
        let base = ancestor.pathKey
        let path = pathKey
        if base == "/" { return path != "/" }
        return path.hasPrefix(base + "/")
    }

    func isSameItem(as other: URL) -> Bool { pathKey == other.pathKey }

    /// True when both URLs name the same file on disk, even if the paths differ in letter case
    /// (case-insensitive volumes) or go through a symlinked folder. Falls back to comparing paths
    /// when either item doesn't exist. Use this before anything that could replace or trash a file.
    func refersToSameFile(as other: URL) -> Bool {
        if isSameItem(as: other) { return true }
        guard isFileURL, other.isFileURL,
              let a = (try? resourceValues(forKeys: [.fileResourceIdentifierKey]))?.fileResourceIdentifier,
              let b = (try? other.resourceValues(forKeys: [.fileResourceIdentifierKey]))?.fileResourceIdentifier else { return false }
        return (a as AnyObject).isEqual(b)
    }

    /// True when `self` is strictly inside `ancestor` on disk (see `refersToSameFile`).
    func isWithin(_ ancestor: URL) -> Bool {
        if isDescendant(of: ancestor) { return true }
        guard isFileURL, ancestor.isFileURL,
              let target = (try? ancestor.resourceValues(forKeys: [.fileResourceIdentifierKey]))?.fileResourceIdentifier else { return false }
        var current = parentFolder
        while true {
            if let id = (try? current.resourceValues(forKeys: [.fileResourceIdentifierKey]))?.fileResourceIdentifier,
               (id as AnyObject).isEqual(target) {
                return true
            }
            if current.pathKey == "/" { return false }
            current = current.parentFolder
        }
    }

    /// The path with `.`/`..` removed, worked out from the string alone (no disk access, unlike
    /// `pathKey`). For hot paths such as command validation on a large selection.
    /// An entry inside an archive has no path of its own, so its whole address is the key.
    var lexicalPathKey: String {
        if scheme == ArchiveService.entryScheme { return absoluteString }
        let path = standardized.path
        return path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
    }

    /// The user's Trash: ~/.Trash, or the Trash on another drive (`<drive>/.Trashes/<uid>`, where macOS
    /// puts items deleted from that drive). Worked out from the path alone.
    var isTrashFolder: Bool {
        let key = lexicalPathKey
        if key == FileManager.trashPathKey { return true }
        guard key.hasSuffix(FileManager.volumeTrashSuffix) else { return false }
        let drive = String(key.dropLast(FileManager.volumeTrashSuffix.count))
        return !drive.isEmpty && VolumeService.isMountPoint(drive)
    }

    /// The root of a mounted drive. Answered from a cached list of mount points (refreshed when drives
    /// mount or unmount), so it never touches the disk.
    var isVolumeRoot: Bool {
        let key = lexicalPathKey
        return key == "/" || VolumeService.isMountPoint(key)
    }

    /// Every folder between `ancestor` (exclusive) and `self` (inclusive), outermost first.
    func folderChain(below ancestor: URL) -> [URL] {
        guard isDescendant(of: ancestor) else { return [] }
        let baseCount = ancestor.pathKey == "/" ? 1 : ancestor.standardizedFileURL.pathComponents.count
        let components = standardizedFileURL.pathComponents
        var chain: [URL] = []
        var current = ancestor.normalizedFolder
        for component in components.dropFirst(baseCount) {
            current = current.appendingPathComponent(component, isDirectory: true)
            chain.append(current)
        }
        return chain
    }
}

extension FileManager {
    /// The user's real home folder. In the sandboxed App Store build, `realHomeDirectory`
    /// points into the app's container instead, which isn't what a file manager should show.
    var realHomeDirectory: URL { FileManager.cachedRealHome }

    /// The user's real Trash folder (`~/.Trash`), avoiding the App Sandbox container.
    var userTrashURL: URL { FileManager.cachedTrash }

    /// Looked up once: the home folder can't change while the app runs.
    private static let cachedRealHome: URL = {
        if let entry = getpwuid(getuid()), let dir = entry.pointee.pw_dir {
            return URL(fileURLWithPath: String(cString: dir), isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser
    }()
    private static let cachedTrash = cachedRealHome.appendingPathComponent(".Trash", isDirectory: true).normalizedFolder
    static let homePathKey = cachedRealHome.lexicalPathKey
    static let trashPathKey = cachedTrash.lexicalPathKey
    /// Where a drive keeps this user's Trash, relative to the drive's root.
    static let volumeTrashSuffix = "/.Trashes/\(getuid())"

    /// ~/Desktop, ~/Documents… in the real home folder (not the sandbox container).
    func userFolderURL(_ directory: SearchPathDirectory) -> URL? {
        guard let containerURL = urls(for: directory, in: .userDomainMask).first else { return nil }
        return realHomeDirectory.appendingPathComponent(containerURL.lastPathComponent, isDirectory: true)
    }
}

/// Finds a listed item by path in constant time (paths compared lexically, never touching the disk).
enum PathIndex {
    /// `lexicalPathKey` → position of the first URL with that path.
    static func make(_ urls: [URL]) -> [String: Int] {
        var index = [String: Int](minimumCapacity: urls.count)
        for (position, url) in urls.enumerated() where index[url.lexicalPathKey] == nil {
            index[url.lexicalPathKey] = position
        }
        return index
    }
}
