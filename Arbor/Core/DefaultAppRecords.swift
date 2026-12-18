import Foundation

/// The macOS default app each type had before Arbor first changed it, so "Remove default" can switch
/// back. macOS itself has no way to clear a default.
final class DefaultAppRecords {
    static let shared = DefaultAppRecords(defaults: .standard)
    private static let key = "OpenWithOriginalDefaults"
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    private var stored: [String: RememberedApp] {
        get {
            guard let data = defaults.data(forKey: Self.key),
                  let value = try? JSONDecoder().decode([String: RememberedApp].self, from: data) else { return [:] }
            return value
        }
        set { defaults.set(try? JSONEncoder().encode(newValue), forKey: Self.key) }
    }

    /// Keeps the first original only: changing a type twice and then removing goes back to the app
    /// it had before Arbor touched it.
    func recordOriginalIfNeeded(type: String, original: RememberedApp?) {
        guard let original, stored[type] == nil else { return }
        stored[type] = original
    }

    func original(for type: String) -> RememberedApp? { stored[type] }

    func clear(type: String) { stored[type] = nil }
}
