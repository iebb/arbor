import AppKit
import UniformTypeIdentifiers

/// Which app acts as the file manager for the rest of macOS: the one other apps' "Show in Finder" and
/// reveal commands open (the global `NSFileViewer` setting), and the one macOS opens folders with.
enum DefaultFileManager {
    static let finder = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app")
    private static let fileViewerKey = "NSFileViewer" as CFString

    /// The app other apps' reveal commands open: Finder unless `NSFileViewer` names an installed app.
    static var fileViewer: URL {
        let id = CFPreferencesCopyValue(fileViewerKey, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) as? String
        return id.flatMap { NSWorkspace.shared.urlForApplication(withBundleIdentifier: $0) } ?? finder
    }

    /// The app macOS opens folders with.
    static var folderHandler: URL {
        NSWorkspace.shared.urlForApplication(toOpen: .folder) ?? finder
    }

    static func displayName(of app: URL) -> String {
        let name = FileManager.default.displayName(atPath: app.path)
        return name.hasSuffix(".app") ? String(name.dropLast(4)) : name
    }

    /// Makes `app` the file manager; pass Finder to undo. Recent macOS versions refuse to let another app
    /// open folders (`paramErr`), and the user can answer "Don't Change"; neither is reported, since
    /// Folder Options shows what took effect.
    static func make(_ app: URL, completion: @escaping (Error?) -> Void) {
        let isFinder = app.standardizedFileURL == finder.standardizedFileURL
        CFPreferencesSetValue(fileViewerKey, isFinder ? nil : Bundle(url: app)?.bundleIdentifier as CFString?,
                              kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        guard folderHandler.standardizedFileURL != app.standardizedFileURL else { return completion(nil) }
        NSWorkspace.shared.setDefaultApplication(at: app, toOpen: .folder) { error in
            DispatchQueue.main.async { completion(error.flatMap { isQuiet($0) ? nil : $0 }) }
        }
    }

    /// "Don't Change" in macOS's prompt, or macOS refusing to change the folder handler.
    static func isQuiet(_ error: Error) -> Bool {
        let nsError = error as NSError
        let codes = [nsError.code, (nsError.userInfo[NSUnderlyingErrorKey] as? NSError)?.code ?? 0]
        return codes.contains { [NSUserCancelledError, Int(userCanceledErr), Int(paramErr)].contains($0) }
    }
}
