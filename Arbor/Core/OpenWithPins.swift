import Foundation
import UniformTypeIdentifiers

/// An app Open with remembers. The bundle ID finds the app again after it moves; the path covers
/// apps without one.
struct RememberedApp: Codable, Equatable {
    var bundleID: String?
    var path: String

    init(bundleID: String?, path: String) {
        self.bundleID = bundleID
        self.path = path
    }

    init(url: URL) {
        self.init(bundleID: Bundle(url: url)?.bundleIdentifier, path: url.path)
    }

    func matches(_ other: RememberedApp) -> Bool {
        path == other.path || (bundleID != nil && bundleID == other.bundleID)
    }
}

/// The key Open with files pins, hidden apps and defaults under: a file's lowercased extension,
/// its type identifier when it has no extension, or `folder` for folders.
enum OpenWithTypeKey {
    static let folder = "folder"

    static func key(for url: URL, isFolder: Bool, contentType: UTType? = nil) -> String {
        if isFolder { return folder }
        let ext = url.pathExtension.lowercased()
        if !ext.isEmpty { return ext }
        let type = contentType ?? (try? url.resourceValues(forKeys: [.contentTypeKey]))?.contentType
        return (type ?? .data).identifier
    }
}

/// Apps you pinned to the top of Open with, or hid from it, for each type key.
/// Pinning an app shows it again if it was hidden; hiding it unpins it.
final class OpenWithPins {
    enum List: String {
        case pinned = "OpenWithPinnedApps"
        case hidden = "OpenWithHiddenApps"

        var opposite: List { self == .pinned ? .hidden : .pinned }
    }

    static let shared = OpenWithPins(defaults: .standard)
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    private func load(_ list: List) -> [String: [RememberedApp]] {
        guard let data = defaults.data(forKey: list.rawValue),
              let stored = try? JSONDecoder().decode([String: [RememberedApp]].self, from: data) else { return [:] }
        return stored
    }

    private func save(_ value: [String: [RememberedApp]], _ list: List) {
        defaults.set(try? JSONEncoder().encode(value.filter { !$0.value.isEmpty }), forKey: list.rawValue)
    }

    func apps(_ list: List, for key: String) -> [RememberedApp] {
        load(list)[key] ?? []
    }

    /// True when the app is on the list for every key.
    func contains(_ list: List, _ app: RememberedApp, keys: [String]) -> Bool {
        let stored = load(list)
        return !keys.isEmpty && keys.allSatisfy { key in stored[key, default: []].contains { $0.matches(app) } }
    }

    func add(_ list: List, _ app: RememberedApp, keys: [String]) {
        var stored = load(list)
        for key in keys where !stored[key, default: []].contains(where: { $0.matches(app) }) {
            stored[key, default: []].append(app)
        }
        save(stored, list)
        remove(list.opposite, app, keys: keys)
    }

    func remove(_ list: List, _ app: RememberedApp, keys: [String]) {
        var stored = load(list)
        for key in keys { stored[key]?.removeAll { $0.matches(app) } }
        save(stored, list)
    }

    /// Apps on the list for every key, in the order they were added for the first key.
    func common(_ list: List, keys: [String]) -> [RememberedApp] {
        guard let first = keys.first else { return [] }
        return apps(list, for: first).filter { contains(list, $0, keys: keys) }
    }
}
