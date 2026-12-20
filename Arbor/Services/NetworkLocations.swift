import AppKit
import NetFS

/// A server the user mapped ("Map network drive"): shown on This Mac and optionally reconnected at launch.
struct NetworkLocation: Codable, Equatable {
    var address: String
    var reconnectAtLaunch: Bool

    var url: URL? { NetworkLocations.normalizedURL(address) }

    var displayName: String {
        guard let url else { return address }
        let share = url.path.split(separator: "/").last.map(String.init)
        if let host = url.host { return share.map { "\($0) (\(host))" } ?? host }
        return address
    }
}

/// Explorer's network drives for the Mac: connect to SMB / NFS / WebDAV / FTP servers (AFP where macOS still has it) with the
/// system's own sign-in sheet, and remember mapped servers.
enum NetworkLocations {
    static let schemes: Set<String> = ["smb", "cifs", "afp", "nfs", "ftp", "http", "https", "webdav", "webdavs", "vnc"]
    private static let storageKey = "NetworkLocations"
    private static let recentKey = "RecentServers"

    /// Accepts `smb://nas/share`, `\\nas\share` (Windows style) and bare `nas/share` (assumed SMB).
    static func normalizedURL(_ text: String) -> URL? {
        var address = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty else { return nil }
        if address.hasPrefix("\\\\") {
            address = "smb://" + address.dropFirst(2).replacingOccurrences(of: "\\", with: "/")
        } else if !address.contains("://") {
            address = "smb://" + address
        }
        guard var url = URL(string: address.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? address),
              let scheme = url.scheme?.lowercased(), schemes.contains(scheme), url.host != nil else { return nil }
        // WebDAV is mounted through macOS's http(s) file system; there is no webdav:// scheme to mount.
        if scheme == "webdav" || scheme == "webdavs", var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) {
            parts.scheme = scheme == "webdav" ? "http" : "https"
            url = parts.url ?? url
        }
        return url
    }

    /// The scheme's NetFS plugin, if this macOS has one (recent macOS dropped AFP).
    static func hasMountPlugin(forScheme scheme: String) -> Bool {
        let bundle = ["cifs": "smb", "https": "http", "ftps": "ftp"][scheme] ?? scheme
        return FileManager.default.fileExists(atPath: "/System/Library/Filesystems/NetFSPlugins/\(bundle).bundle")
    }

    enum Mounting: Equatable {
        /// Connect and show the share as a drive.
        case mount
        /// Not a file server (vnc): hand it to the app macOS picks.
        case openInApp
        /// A file server type this Mac can't mount (AFP on recent macOS).
        case unsupported
    }

    /// What connecting to `url` does. http(s) is mounted as WebDAV, as Finder's Connect to Server does.
    static func mounting(for url: URL, hasPlugin: (String) -> Bool = hasMountPlugin(forScheme:)) -> Mounting {
        guard let scheme = url.scheme?.lowercased() else { return .unsupported }
        guard ["smb", "cifs", "afp", "nfs", "ftp", "http", "https"].contains(scheme) else { return .openInApp }
        return hasPlugin(scheme) ? .mount : .unsupported
    }

    /// Why a mount failed, in words: NetFS returns an errno (or an OSStatus when negative).
    static func failureReason(status: Int32) -> String {
        switch status {
        case EAUTH, EACCES, EPERM:
            return String(localized: "The user name or password is incorrect, or you don't have access to this share.")
        case EHOSTUNREACH, EHOSTDOWN, ETIMEDOUT, ECONNREFUSED, ENETUNREACH, ENETDOWN:
            return String(localized: "The server can't be reached. Check the address and your network connection.")
        case ENOENT, -6003:  // -6003: NetFS's "no shares available"
            return String(localized: "The server doesn't have a share with that name.")
        case ENOTSUP, EPROTONOSUPPORT, EPFNOSUPPORT:
            return String(localized: "This Mac can't connect to this kind of server.")
        default:
            if status > 0 { return String(cString: strerror(status)) }
            return NSError(domain: NSOSStatusErrorDomain, code: Int(status)).localizedDescription
        }
    }

    static func connectionError(for url: URL, status: Int32) -> NSError {
        NSError(domain: NSPOSIXErrorDomain, code: Int(status), userInfo: [
            NSLocalizedDescriptionKey: String(localized: "Arbor couldn't connect to “\(url.absoluteString)”."),
            NSLocalizedRecoverySuggestionErrorKey: failureReason(status: status),
        ])
    }

    // MARK: Saved locations

    static var saved: [NetworkLocation] {
        get {
            guard let data = UserDefaults.standard.data(forKey: storageKey),
                  let list = try? JSONDecoder().decode([NetworkLocation].self, from: data) else { return [] }
            return list
        }
        set {
            UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: storageKey)
            NotificationCenter.default.post(name: .arborVolumesChanged, object: nil)
        }
    }

    static func save(_ location: NetworkLocation) {
        var list = saved.filter { $0.address.lowercased() != location.address.lowercased() }
        list.append(location)
        saved = list
    }

    static func forget(_ address: String) {
        saved = saved.filter { $0.address.lowercased() != address.lowercased() }
    }

    static var recentServers: [String] {
        get { UserDefaults.standard.stringArray(forKey: recentKey) ?? [] }
        set { UserDefaults.standard.set(Array(newValue.prefix(10)), forKey: recentKey) }
    }

    // MARK: Mounting

    /// The mount point of an already-connected share, if any.
    static func mountedURL(for url: URL) -> URL? {
        guard let host = url.host?.lowercased() else { return nil }
        let share = url.path.split(separator: "/").first.map { String($0).lowercased() }
        // From the cached drive list: asking a dead share for its address could hang the main thread.
        for volume in VolumeService.mountedVolumes() where volume.isNetwork {
            guard let remote = volume.remountURL, remote.host?.lowercased() == host else { continue }
            let remoteShare = remote.path.split(separator: "/").first.map { String($0).lowercased() }
            if share == nil || remoteShare == share { return volume.url }
        }
        return nil
    }

    /// Mounts the share (macOS asks for a name and password if needed) and calls back with the mount point.
    static func connect(_ url: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        if let mounted = mountedURL(for: url) { return completion(.success(mounted)) }
        var request: AsyncRequestID?
        let status = NetFSMountURLAsync(url as CFURL, nil, nil, nil, nil, nil, &request, DispatchQueue.main) { status, _, mountpoints in
            let points = (mountpoints as? [String]) ?? []
            if status == 0, let first = points.first {
                NotificationCenter.default.post(name: .arborVolumesChanged, object: nil)
                completion(.success(URL(fileURLWithPath: first, isDirectory: true).normalizedFolder))
            } else if status == Int32(ECANCELED) || status == Int32(userCanceledErr) {
                completion(.failure(CocoaError(.userCancelled)))
            } else {
                completion(.failure(connectionError(for: url, status: status == 0 ? ENOENT : status)))
            }
        }
        if status != 0 {
            completion(.failure(connectionError(for: url, status: status)))
        }
    }

    /// "Reconnect at sign-in": mounts mapped servers in the background when Arbor starts.
    static func reconnectSaved() {
        for location in saved where location.reconnectAtLaunch {
            guard let url = location.url, mounting(for: url) == .mount, mountedURL(for: url) == nil else { continue }
            connect(url) { _ in }
        }
    }
}

/// Explorer's "Map network drive" / Finder's "Connect to Server" dialog.
enum ConnectToServerDialog {
    struct Answer {
        let url: URL
        let remember: Bool
        let reconnect: Bool
    }

    static func run(prefill: String? = nil, mapping: Bool) -> Answer? {
        let alert = NSAlert()
        alert.messageText = mapping ? String(localized: "Map network drive") : String(localized: "Connect to Server")
        alert.informativeText = String(localized: "Type a server address, for example smb://nas/Share or \\\\nas\\Share.")
        alert.addButton(withTitle: String(localized: "Connect"))
        alert.addButton(withTitle: String(localized: "Cancel"))

        let field = NSComboBox(frame: NSRect(x: 0, y: 0, width: 320, height: 26))
        field.translatesAutoresizingMaskIntoConstraints = false
        field.widthAnchor.constraint(equalToConstant: 320).isActive = true
        field.addItems(withObjectValues: NetworkLocations.recentServers)
        field.stringValue = prefill ?? NetworkLocations.recentServers.first ?? "smb://"
        field.completes = true
        let remember = NSButton(checkboxWithTitle: String(localized: "Show on This Mac"), target: nil, action: nil)
        remember.state = mapping ? .on : .off
        let reconnect = NSButton(checkboxWithTitle: String(localized: "Reconnect when Arbor starts"), target: nil, action: nil)
        reconnect.state = mapping ? .on : .off
        let stack = NSStackView(views: [field, remember, reconnect])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 8
        stack.frame = NSRect(origin: .zero, size: NSSize(width: 320, height: max(84, stack.fittingSize.height)))
        alert.accessoryView = stack
        alert.window.initialFirstResponder = field

        while alert.runModal() == .alertFirstButtonReturn {
            guard let url = NetworkLocations.normalizedURL(field.stringValue) else {
                let problem = NSAlert()
                problem.messageText = String(localized: "That isn't a server address Arbor understands.")
                problem.informativeText = String(localized: "Use smb://, nfs://, ftp://, webdav:// (or https://), or \\\\server\\share.")
                problem.runModal()
                continue
            }
            var recent = NetworkLocations.recentServers.filter { $0 != field.stringValue }
            recent.insert(field.stringValue, at: 0)
            NetworkLocations.recentServers = recent
            return Answer(url: url, remember: remember.state == .on, reconnect: reconnect.state == .on && remember.state == .on)
        }
        return nil
    }
}
