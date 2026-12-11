import AppKit
import UniformTypeIdentifiers

/// Builds Open with from what installed apps tell macOS (Launch Services) plus your pins.
/// Arbor knows nothing about particular apps.
enum OpenWithService {
    struct Entry: Equatable {
        enum Role: Equatable { case pinned, defaultApp, suggested }
        let appURL: URL
        let role: Role
    }

    static var pins: OpenWithPins { .shared }
    static var records: DefaultAppRecords { .shared }

    // MARK: Selection

    static func isFolder(_ url: URL) -> Bool {
        let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey])
        return values?.isDirectory == true && values?.isPackage != true
    }

    /// One key per distinct type in the selection, in selection order.
    static func typeKeys(for urls: [URL]) -> [String] {
        var seen = Set<String>()
        return urls.map { OpenWithTypeKey.key(for: $0, isFolder: isFolder($0)) }.filter { seen.insert($0).inserted }
    }

    /// The one content type shared by every selected file, or nil for folders and mixed types.
    /// This is what a macOS default app is set for.
    static func commonFileType(for urls: [URL]) -> UTType? {
        guard !urls.isEmpty, !urls.contains(where: isFolder) else { return nil }
        let types = urls.map { url -> UTType? in
            (try? url.resourceValues(forKeys: [.contentTypeKey]))?.contentType
                ?? UTType(filenameExtension: url.pathExtension)
        }
        guard let first = types.first ?? nil, types.allSatisfy({ $0 == first }) else { return nil }
        return first
    }

    // MARK: Menu entries

    static func entries(for urls: [URL]) -> [Entry] {
        guard let first = urls.first else { return [] }
        let workspace = NSWorkspace.shared
        let keys = typeKeys(for: urls)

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
        let hidden = keys.flatMap { pins.apps(.hidden, for: $0) }
        return merge(
            pinned: pins.common(.pinned, keys: keys).compactMap(resolve),
            defaultApp: defaultApp,
            registered: registered,
            isHidden: { app in hidden.contains { $0.matches(RememberedApp(url: app)) } },
            excluding: Bundle.main.bundleURL
        )
    }

    /// Pinned apps in pin order, then the default, then the other registered apps by name. Each app
    /// once (two copies of one app count once), never Arbor itself, and no hidden apps except pinned ones.
    static func merge(pinned: [URL], defaultApp: URL?, registered: [URL], isHidden: (URL) -> Bool, excluding own: URL?) -> [Entry] {
        var seenPaths: Set<String> = own.map { [$0.pathKey] } ?? []
        var seenNames = Set<String>()
        var result: [Entry] = []
        func add(_ url: URL, _ role: Entry.Role) {
            guard seenPaths.insert(url.pathKey).inserted, seenNames.insert(displayName(of: url).lowercased()).inserted else { return }
            result.append(Entry(appURL: url, role: role))
        }
        pinned.forEach { add($0, .pinned) }
        if let defaultApp, !isHidden(defaultApp) { add(defaultApp, .defaultApp) }
        sortedByName(registered).filter { !isHidden($0) }.forEach { add($0, .suggested) }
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

    /// Where a remembered app is now: its saved path, else wherever macOS finds its bundle ID.
    static func resolve(_ app: RememberedApp) -> URL? {
        if FileManager.default.fileExists(atPath: app.path) { return URL(fileURLWithPath: app.path) }
        return app.bundleID.flatMap { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) }
    }

    /// Every app in the usual Applications folders (one level of subfolders too), for the picker.
    static func installedApps() -> [URL] {
        let fm = FileManager.default
        let roots = [
            URL(fileURLWithPath: "/Applications"),
            fm.realHomeDirectory.appendingPathComponent("Applications"),
            URL(fileURLWithPath: "/System/Applications"),
            URL(fileURLWithPath: "/System/Applications/Utilities"),
        ]
        var result: [URL] = []
        var seen = Set<String>()
        func add(_ url: URL) {
            let id = Bundle(url: url)?.bundleIdentifier ?? url.pathKey
            if seen.insert(id).inserted { result.append(url) }
        }
        for root in roots {
            for child in (try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles])) ?? [] {
                if child.pathExtension == "app" {
                    add(child)
                } else if (try? child.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true {
                    let nested = (try? fm.contentsOfDirectory(at: child, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])) ?? []
                    nested.filter { $0.pathExtension == "app" }.forEach(add)
                }
            }
        }
        return result
    }

    // MARK: Default app (macOS-wide)

    static var canChangeDefaults: Bool { Edition.canSetDefaultFolderViewer }

    static func currentDefault(for type: UTType) -> URL? {
        NSWorkspace.shared.urlForApplication(toOpen: type)
    }

    /// Makes `app` the macOS default for `type`, saving the original default the first time.
    /// macOS asks the user to confirm; declining comes back as an error `isUserCancel` recognizes.
    static func setDefault(_ app: URL, for type: UTType, completion: @escaping (Error?) -> Void) {
        let original = currentDefault(for: type).map(RememberedApp.init(url:))
        NSWorkspace.shared.setDefaultApplication(at: app, toOpen: type) { error in
            DispatchQueue.main.async {
                if error == nil { records.recordOriginalIfNeeded(type: type.identifier, original: original) }
                completion(error)
            }
        }
    }

    /// True for "Don't Change" in macOS's confirmation, which isn't worth an alert.
    static func isUserCancel(_ error: Error) -> Bool {
        let nsError = error as NSError
        return nsError.code == NSUserCancelledError || nsError.code == Int(userCanceledErr)
    }

    /// The app "Remove default" switches back to; nil when Arbor never changed this type (or that app is gone).
    static func originalDefault(for type: UTType) -> URL? {
        records.original(for: type.identifier).flatMap(resolve)
    }

    static func removeDefault(for type: UTType, completion: @escaping (Error?) -> Void) {
        guard let original = originalDefault(for: type) else { return completion(CocoaError(.featureUnsupported)) }
        NSWorkspace.shared.setDefaultApplication(at: original, toOpen: type) { error in
            DispatchQueue.main.async {
                if error == nil { records.clear(type: type.identifier) }
                completion(error)
            }
        }
    }
}
