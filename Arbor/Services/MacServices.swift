import AppKit
import UniformTypeIdentifiers

/// One file Service an installed app or Automator Quick Action offers — the macOS way apps add
/// right-click actions, and the closest thing to a Windows shell extension.
struct FileService: Hashable {
    /// The `NSMenuItem` name the system knows the Service by; may contain "/" for a submenu path.
    let serviceName: String
    let bundleID: String
    let message: String
    /// The app, `.workflow` or `.service` bundle that provides it (used for the icon).
    let providerURL: URL
    /// Type identifiers the Service takes; empty means any file or folder.
    let fileTypes: [String]

    var title: String { serviceName.split(separator: "/").last.map(String.init) ?? serviceName }

    /// True when every selected type fits one of the Service's types.
    func accepts(_ types: [UTType]) -> Bool {
        guard !fileTypes.isEmpty else { return true }
        let accepted = fileTypes.compactMap { UTType($0) }
        return types.allSatisfy { type in accepted.contains { type.conforms(to: $0) } }
    }
}

/// Finds the file Services installed on this Mac and runs them on a selection. Arbor knows nothing
/// about particular apps: whatever an installed app or workflow declares in `NSServices` shows up.
enum MacServices {
    /// Services limited to the system file manager are meant for Arbor too, because Arbor replaces it.
    static let fileManagerBundleID = "com.apple.finder"
    private static let fileSendTypes: Set<String> = ["NSFilenamesPboardType", "public.file-url"]

    /// The app identifiers a Service may be limited to and still show in Arbor.
    static var allowedContexts: Set<String> {
        var contexts: Set<String> = ["*", fileManagerBundleID]
        if let own = Bundle.main.bundleIdentifier { contexts.insert(own) }
        return contexts
    }

    /// Reads one `NSServices` entry. Returns nil when it doesn't take files or is limited to other apps.
    static func parse(_ entry: [String: Any], bundleID: String, providerURL: URL, allowedContexts: Set<String> = allowedContexts) -> FileService? {
        guard let menu = entry["NSMenuItem"] as? [String: Any],
              let name = menu["default"] as? String, !name.isEmpty,
              let message = entry["NSMessage"] as? String else { return nil }
        let fileTypes = entry["NSSendFileTypes"] as? [String] ?? []
        let sendTypes = entry["NSSendTypes"] as? [String] ?? []
        guard !fileTypes.isEmpty || sendTypes.contains(where: fileSendTypes.contains) else { return nil }

        let contexts: [[String: Any]]
        switch entry["NSRequiredContext"] {
        case let one as [String: Any]: contexts = [one]
        case let many as [[String: Any]]: contexts = many
        default: contexts = []
        }
        // An array of contexts means any one of them may match (Apple's Services rules). A context that
        // names no app doesn't limit which app shows the Service.
        let allowed = contexts.isEmpty || contexts.contains { context in
            switch context["NSApplicationIdentifier"] {
            case let one as String: return allowedContexts.contains(one)
            case let many as [String]: return many.contains(where: allowedContexts.contains)
            default: return true
            }
        }
        guard allowed else { return nil }
        return FileService(serviceName: name, bundleID: bundleID, message: message, providerURL: providerURL, fileTypes: fileTypes)
    }

    /// The System Settings key for a Service, as `pbs` stores it.
    static func statusKey(bundleID: String, serviceName: String, message: String) -> String {
        "\(bundleID) - \(serviceName) - \(message)"
    }

    /// Every file Service in the Services and Applications folders, minus the ones turned off for
    /// right-click in System Settings › Keyboard › Keyboard Shortcuts › Services.
    static func scan() -> [FileService] {
        let fm = FileManager.default
        let home = fm.realHomeDirectory
        let folders = [
            home.appendingPathComponent("Library/Services"),
            URL(fileURLWithPath: "/Library/Services"),
            URL(fileURLWithPath: "/System/Library/Services"),
            home.appendingPathComponent("Applications"),
            URL(fileURLWithPath: "/Applications"),
            URL(fileURLWithPath: "/Applications/Utilities"),
            URL(fileURLWithPath: "/System/Applications"),
            URL(fileURLWithPath: "/System/Applications/Utilities"),
        ]
        let bundleExtensions: Set<String> = ["app", "workflow", "service"]
        let disabled = disabledServiceKeys()
        var seen = Set<String>()
        var result: [FileService] = []
        for folder in folders {
            let children = (try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])) ?? []
            for bundle in children where bundleExtensions.contains(bundle.pathExtension.lowercased()) {
                guard let info = NSDictionary(contentsOf: bundle.appendingPathComponent("Contents/Info.plist")) as? [String: Any],
                      let entries = info["NSServices"] as? [[String: Any]] else { continue }
                let bundleID = info["CFBundleIdentifier"] as? String ?? ""
                if bundleID == Bundle.main.bundleIdentifier { continue }
                for entry in entries {
                    guard let service = parse(entry, bundleID: bundleID, providerURL: bundle) else { continue }
                    let keys = [bundleID, "(null)"].map { statusKey(bundleID: $0, serviceName: service.serviceName, message: service.message) }
                    guard !keys.contains(where: disabled.contains), seen.insert(service.serviceName).inserted else { continue }
                    result.append(service)
                }
            }
        }
        return result.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    /// Keys of Services turned off for right-click menus in System Settings.
    static func disabledServiceKeys(status: [String: Any]? = servicesStatus()) -> Set<String> {
        Set((status ?? [:]).compactMap { key, value in
            guard let flags = value as? [String: Any], let enabled = flags["enabled_context_menu"] as? Bool else { return nil }
            return enabled ? nil : key
        })
    }

    /// System Settings' Services switches. The sandboxed edition can't open the `pbs` domain through
    /// UserDefaults (it would read its own container), so it reads the preferences file itself, which
    /// works once the user has allowed the home folder. Until then every service counts as switched on.
    static func servicesStatus() -> [String: Any]? {
        if Edition.isAppStore {
            let file = FileManager.default.realHomeDirectory.appendingPathComponent("Library/Preferences/pbs.plist")
            return (NSDictionary(contentsOf: file) as? [String: Any])?["NSServicesStatus"] as? [String: Any]
        }
        return UserDefaults(suiteName: "pbs")?.dictionary(forKey: "NSServicesStatus")
    }

    // Touched on the main thread only; the scan itself runs in the background.
    private static var cached: (date: Date, services: [FileService])?
    private static var isRefreshing = false
    private static let cacheLifetime: TimeInterval = 30

    /// Reads the installed Services in the background so the first right-click doesn't wait for it.
    static func prewarm() {
        refreshInBackground()
    }

    private static func refreshInBackground() {
        guard !isRefreshing else { return }
        isRefreshing = true
        DispatchQueue.global(qos: .utility).async {
            let services = scan()
            DispatchQueue.main.async {
                cached = (Date(), services)
                isRefreshing = false
            }
        }
    }

    /// Services that accept every item in the selection. Only the very first call reads the installed
    /// list itself; after that a list older than 30 seconds is used once more while a fresh one is read
    /// in the background, so newly installed apps and workflows show up quickly without a right-click
    /// ever waiting on the Applications folder. Types are read once per distinct type in the selection.
    static func services(for urls: [URL], isFolder: (URL) -> Bool = OpenWithService.isFolder) -> [FileService] {
        guard !urls.isEmpty else { return [] }
        if let current = cached {
            if Date().timeIntervalSince(current.date) >= cacheLifetime { refreshInBackground() }
        } else {
            cached = (Date(), scan())
        }
        let types = OpenWithService.representatives(for: urls, isFolder: isFolder).map { rep -> UTType in
            (try? rep.url.resourceValues(forKeys: [.contentTypeKey]))?.contentType ?? (rep.isFolder ? .folder : .item)
        }
        return cached?.services.filter { $0.accepts(types) } ?? []
    }

    /// Hands the selection to the Service on a private pasteboard, as Finder does.
    @discardableResult
    static func perform(_ service: FileService, with urls: [URL]) -> Bool {
        let pasteboard = NSPasteboard.withUniqueName()
        pasteboard.clearContents()
        pasteboard.writeObjects(urls as [NSURL])
        // Older Services read the list of paths under the legacy file-names type.
        let filenames = NSPasteboard.PasteboardType("NSFilenamesPboardType")
        pasteboard.addTypes([filenames], owner: nil)
        pasteboard.setPropertyList(urls.map(\.path), forType: filenames)
        let started = NSPerformService(service.serviceName, pasteboard)
        // The provider may start and read the pasteboard after this returns.
        DispatchQueue.main.asyncAfter(deadline: .now() + 120) { pasteboard.releaseGlobally() }
        return started
    }
}
