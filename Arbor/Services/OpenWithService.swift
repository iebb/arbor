import AppKit
import UniformTypeIdentifiers

/// Builds Open with from what installed apps tell macOS (Launch Services).
/// Arbor knows nothing about particular apps.
enum OpenWithService {
    struct Entry: Equatable {
        enum Role: Equatable { case defaultApp, suggested }
        let appURL: URL
        let role: Role
    }

    // MARK: Selection

    static func isFolder(_ url: URL) -> Bool {
        let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
        return values?.isDirectory == true && values?.isPackage != true
    }

    // MARK: Menu entries

    /// The apps that can open every item in `urls`, for files, folders or a mix of both.
    static func entries(for urls: [URL]) -> [Entry] {
        guard let first = urls.first else { return [] }
        let workspace = NSWorkspace.shared

        var registered = workspace.urlsForApplications(toOpen: first)
        for url in urls.dropFirst() {
            let allowed = Set(workspace.urlsForApplications(toOpen: url).map(\.pathKey))
            registered.removeAll { !allowed.contains($0.pathKey) }
        }
        // A folder's default is a file manager, so only files show a "(default)" app.
        var defaultApp: URL?
        if !urls.contains(where: isFolder), let app = workspace.urlForApplication(toOpen: first),
           urls.allSatisfy({ workspace.urlForApplication(toOpen: $0)?.pathKey == app.pathKey }) {
            defaultApp = app
        }
        // Other copies of Arbor (say, a second build) aren't offered either.
        registered.removeAll(where: isOtherCopyOfArbor)
        return merge(defaultApp: defaultApp, registered: registered, excluding: Bundle.main.bundleURL)
    }

    /// The default first, then the other registered apps by name. Each app once (two copies of one
    /// app count once), and never Arbor itself.
    static func merge(defaultApp: URL?, registered: [URL], excluding own: URL?) -> [Entry] {
        var seenPaths: Set<String> = own.map { [$0.pathKey] } ?? []
        var seenNames = Set<String>()
        var result: [Entry] = []
        func add(_ url: URL, _ role: Entry.Role) {
            guard seenPaths.insert(url.pathKey).inserted, seenNames.insert(displayName(of: url).lowercased()).inserted else { return }
            result.append(Entry(appURL: url, role: role))
        }
        if let defaultApp { add(defaultApp, .defaultApp) }
        sortedByName(registered).forEach { add($0, .suggested) }
        return result
    }

    // MARK: Apps

    static func isOtherCopyOfArbor(_ app: URL) -> Bool {
        Bundle.main.bundleIdentifier != nil && Bundle(url: app)?.bundleIdentifier == Bundle.main.bundleIdentifier
    }

    static func displayName(of app: URL) -> String {
        let name = FileManager.default.displayName(atPath: app.path)
        return name.hasSuffix(".app") ? String(name.dropLast(4)) : name
    }

    static func sortedByName(_ apps: [URL]) -> [URL] {
        apps.sorted { displayName(of: $0).localizedStandardCompare(displayName(of: $1)) == .orderedAscending }
    }
}
