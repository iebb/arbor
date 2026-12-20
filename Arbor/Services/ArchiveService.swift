import AppKit
import CryptoKit
import UniformTypeIdentifiers

/// Supported archive formats for compressing, extracting, and browsing as folders.
enum ArchiveFormat: String, CaseIterable {
    case zip
    case sevenZip
    case tarGz
    case tarBz2
    case tarXz
    case tar

    var fileExtension: String {
        switch self {
        case .zip: return "zip"
        case .sevenZip: return "7z"
        case .tarGz: return "tar.gz"
        case .tarBz2: return "tar.bz2"
        case .tarXz: return "tar.xz"
        case .tar: return "tar"
        }
    }

    var shortName: String {
        switch self {
        case .zip: return "zip"
        case .sevenZip: return "7z"
        case .tarGz: return "tar.gz"
        case .tarBz2: return "tar.bz2"
        case .tarXz: return "tar.xz"
        case .tar: return "tar"
        }
    }

    var title: String {
        switch self {
        case .zip: return String(localized: "ZIP Archive (.zip)")
        case .sevenZip: return String(localized: "7z Archive (.7z)")
        case .tarGz: return String(localized: "TAR.GZ Archive (.tar.gz)")
        case .tarBz2: return String(localized: "TAR.BZ2 Archive (.tar.bz2)")
        case .tarXz: return String(localized: "TAR.XZ Archive (.tar.xz)")
        case .tar: return String(localized: "TAR Archive (.tar)")
        }
    }

    static func detect(for url: URL) -> ArchiveFormat? {
        var lower = url.lastPathComponent.lowercased()
        // The first part of a split archive ("Photos.7z.001", made by Arbor or 7-Zip) opens as the whole.
        if lower.hasSuffix(".001") { lower = String(lower.dropLast(4)) }
        if lower.hasSuffix(".tar.gz") || lower.hasSuffix(".tgz") { return .tarGz }
        if lower.hasSuffix(".tar.bz2") || lower.hasSuffix(".tbz2") || lower.hasSuffix(".tbz") { return .tarBz2 }
        if lower.hasSuffix(".tar.xz") || lower.hasSuffix(".txz") { return .tarXz }
        if lower.hasSuffix(".tar") { return .tar }
        if lower.hasSuffix(".7z") { return .sevenZip }
        if lower.hasSuffix(".zip") { return .zip }
        return nil
    }

    static func strippedBaseName(for url: URL) -> String {
        var name = url.lastPathComponent
        if name.lowercased().hasSuffix(".001") { name = String(name.dropLast(4)) }
        let lower = name.lowercased()
        for suffix in [".tar.gz", ".tar.bz2", ".tar.xz", ".tgz", ".tbz2", ".tbz", ".txz", ".tar", ".7z", ".zip"] {
            if lower.hasSuffix(suffix) {
                return String(name.dropLast(suffix.count))
            }
        }
        return url.deletingPathExtension().lastPathComponent
    }
}

enum CompressionLevel: Int, CaseIterable {
    case store = 0
    case fastest = 1
    case fast = 3
    case normal = 5
    case maximum = 7
    case ultra = 9

    var title: String {
        switch self {
        case .store: return String(localized: "0 - Store")
        case .fastest: return String(localized: "1 - Fastest")
        case .fast: return String(localized: "3 - Fast")
        case .normal: return String(localized: "5 - Normal")
        case .maximum: return String(localized: "7 - Maximum")
        case .ultra: return String(localized: "9 - Ultra")
        }
    }
}

enum CompressionMethod: String, CaseIterable {
    case lzma2 = "LZMA2"
    case lzma = "LZMA"
    case bzip2 = "BZip2"
    case deflate = "Deflate"
    case ppmd = "PPMd"
    case copy = "Copy"

    var bsdtar7zName: String {
        switch self {
        case .lzma2: return "lzma2"
        case .lzma: return "lzma1"
        case .bzip2: return "bzip2"
        case .deflate: return "deflate"
        case .ppmd: return "ppmd"
        case .copy: return "store"
        }
    }

    static func supported(for format: ArchiveFormat, has7zCLI: Bool) -> [CompressionMethod] {
        switch format {
        case .sevenZip:
            return has7zCLI ? [.lzma2, .lzma, .ppmd, .bzip2, .deflate, .copy] : [.lzma2, .lzma, .bzip2, .deflate, .copy]
        case .zip:
            return [.deflate, .copy]
        case .tarGz:
            return [.deflate]
        case .tarBz2:
            return [.bzip2]
        case .tarXz:
            return [.lzma2]
        case .tar:
            return [.copy]
        }
    }
}

/// Full 7-Zip–style advanced archive configuration.
struct ArchiveCompressionOptions {
    var archiveName: String
    var destinationFolder: URL
    var format: ArchiveFormat = .sevenZip
    var level: CompressionLevel = .normal
    var method: CompressionMethod = .lzma2
    var dictionarySize: String = ""
    var solidArchive: Bool = true
    var splitVolumeSize: String = ""
    var password: String = ""
    var encryptFileNames: Bool = false
    var deleteAfterCompression: Bool = false
    var excludeMacMetadata: Bool = true

    var destinationURL: URL {
        destinationFolder.appendingPathComponent(archiveName)
    }
}

/// Why an archive operation refused to run.
enum ArchiveError: LocalizedError {
    /// Something already has the archive's name. Callers ask the user and move it to the Trash first;
    /// the archive service itself never deletes anything.
    case destinationExists(URL)
    /// The archive's name is one of the items being compressed (or inside one of them).
    case destinationIsSource(URL)
    /// A password was given for a format (or engine) that can't encrypt. Refused rather than silently
    /// making an unprotected archive.
    case passwordUnsupported
    /// Split volumes were asked for a format (or engine) that can't split.
    case splitUnsupported
    /// zip/tar/7z failed; `message` is what it printed, `status` its exit code.
    case toolFailed(message: String, status: Int32 = 1)
    /// The entry is encrypted and no password, or a wrong one (`wrong`), was given.
    case passwordRequired(wrong: Bool)

    var errorDescription: String? {
        switch self {
        case .passwordUnsupported:
            return String(localized: "This archive format can't be password-protected. Choose ZIP, or install 7-Zip to protect 7z archives.")
        case .splitUnsupported:
            return String(localized: "This archive format can't be split into volumes.")
        case .passwordRequired(let wrong):
            return wrong ? String(localized: "The password is incorrect.") : String(localized: "This archive is password-protected.")
        case .toolFailed(let message, _):
            return message.isEmpty ? String(localized: "The archive tool reported an error.") : message
        case .destinationExists(let url):
            return String(localized: "“\(url.lastPathComponent)” already exists.")
        case .destinationIsSource(let url):
            return String(localized: "The archive can't be saved as “\(url.lastPathComponent)”, because that's one of the items being compressed.")
        }
    }
}

/// Built-in zipper, unzipper, and virtual folder reader for `.zip`, `.7z`, and `.tar*` archives.
/// Uses native macOS `/usr/bin/tar` (libarchive 7zip + tar), `/usr/bin/ditto`, `/usr/bin/zip`, and
/// automatically upgrades to installed `7zz`/`7z` when available for AES-256 encryption, split volumes, and tuning.
enum ArchiveService {
    /// Synthetic URL scheme used to represent entries inside an archive as `FileItem`s.
    static let entryScheme = "arbor-archive"

    static func isSupportedArchive(_ url: URL) -> Bool {
        ArchiveFormat.detect(for: url) != nil
    }

    /// Detects an installed 7-Zip binary (`7zz`, `7z`, or `7za`) outside the App Sandbox.
    static func sevenZipExecutablePath() -> String? {
        #if APPSTORE
        return nil
        #else
        let candidates = [
            "/opt/homebrew/bin/7zz",
            "/opt/homebrew/bin/7z",
            "/usr/local/bin/7zz",
            "/usr/local/bin/7z",
            "/opt/homebrew/bin/7za",
            "/usr/local/bin/7za",
        ]
        return candidates.first { FileManager.default.isExecutableFile(atPath: $0) }
        #endif
    }

    /// Encodes an archive entry as a synthetic URL so it flows through Details/Icon views cleanly.
    static func entryURL(archive: URL, innerPath: String, isDirectory: Bool) -> URL {
        var comps = URLComponents()
        comps.scheme = entryScheme
        comps.host = "entry"
        comps.queryItems = [
            URLQueryItem(name: "archive", value: archive.pathKey),
            URLQueryItem(name: "path", value: innerPath),
            URLQueryItem(name: "dir", value: isDirectory ? "1" : "0"),
        ]
        return comps.url ?? archive
    }

    static func parseEntryURL(_ url: URL) -> (archive: URL, innerPath: String, isDirectory: Bool)? {
        guard url.scheme == entryScheme,
              let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let archivePath = comps.queryItems?.first(where: { $0.name == "archive" })?.value,
              let innerPath = comps.queryItems?.first(where: { $0.name == "path" })?.value else { return nil }
        let isDir = comps.queryItems?.first(where: { $0.name == "dir" })?.value == "1"
        return (URL(fileURLWithPath: archivePath), innerPath, isDir)
    }

    // MARK: Safe arguments

    /// File names as zip/tar/7z arguments. A leading "./" keeps a name such as "-m" (zip's
    /// delete-originals switch) from being read as an option; all three tools store it as "-m".
    static func fileArguments(_ names: [String]) -> [String] {
        names.map { $0.hasPrefix("-") ? "./" + $0 : $0 }
    }

    /// An archive entry name as an unzip pattern that matches only that entry: unzip treats
    /// `*`, `?` and `[` as wildcards and a leading `-` as an option, so each is bracketed.
    static func unzipPattern(_ path: String) -> String {
        var result = ""
        for (index, char) in path.enumerated() {
            switch char {
            case "[": result += "[[]"
            case "*": result += "[*]"
            case "?": result += "[?]"
            case "-" where index == 0: result += "[-]"
            default: result.append(char)
            }
        }
        return result
    }

    /// Refuses names that would overwrite an existing item or one of the sources.
    static func checkDestination(_ destination: URL, sources: [URL]) throws {
        if sources.contains(where: { destination.refersToSameFile(as: $0) || destination.isWithin($0) }) {
            throw ArchiveError.destinationIsSource(destination)
        }
        if FileManager.default.fileExists(atPath: destination.path) {
            throw ArchiveError.destinationExists(destination)
        }
    }

    // MARK: Compress (Quick & Advanced)

    /// Quick one-click compression into `format` using sensible defaults.
    static func compress(_ sources: [URL], format: ArchiveFormat, into destinationFolder: URL? = nil) throws -> URL {
        guard let first = sources.first else { throw CocoaError(.fileNoSuchFile) }
        let parent = first.parentFolder
        let targetDir = destinationFolder ?? parent
        let fm = FileManager.default
        let isFolder = (try? first.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
        let baseName = sources.count == 1
            ? NameGenerator.split(first.lastPathComponent, isFolder: isFolder).base
            : parent.lastPathComponent
        let archiveName = NameGenerator.uniqueName(base: baseName.isEmpty ? String(localized: "Archive") : baseName, ext: format.fileExtension) {
            fm.fileExists(atPath: targetDir.appendingPathComponent($0).path)
        }
        let defaultMethod = CompressionMethod.supported(for: format, has7zCLI: sevenZipExecutablePath() != nil).first ?? .deflate
        let options = ArchiveCompressionOptions(
            archiveName: archiveName,
            destinationFolder: targetDir,
            format: format,
            level: .normal,
            method: defaultMethod
        )
        return try compress(sources, options: options)
    }

    /// Whether `format` can be password-protected with the tools available (ZIP always; 7z needs 7-Zip).
    static func supportsPassword(_ format: ArchiveFormat, has7zCLI: Bool) -> Bool {
        format == .zip || (format == .sevenZip && has7zCLI)
    }

    /// Whether `format` can be split into volumes with the tools available.
    static func supportsSplitVolumes(_ format: ArchiveFormat, has7zCLI: Bool) -> Bool {
        format == .zip || (format == .sevenZip && has7zCLI)
    }

    /// Advanced 7-Zip–style compression supporting format, level, method, dictionary, solid mode,
    /// split volumes, password encryption, and macOS metadata exclusion.
    ///
    /// The tools write into a hidden staging folder next to the destination; only a finished archive is
    /// moved into place, so a failed or cancelled run never leaves a half-written file behind. A password
    /// or split size the format can't honour is refused, never silently dropped.
    static func compress(_ sources: [URL], options: ArchiveCompressionOptions) throws -> URL {
        guard let first = sources.first else { throw CocoaError(.fileNoSuchFile) }
        let parent = first.parentFolder
        let destination = options.destinationURL
        let fm = FileManager.default
        let sevenZip = sevenZipExecutablePath()
        // Never delete what's already there: the caller asks the user and trashes it (undoably) first.
        // zip would also silently *add to* an existing archive instead of replacing it.
        try checkDestination(destination, sources: sources)
        if !options.password.isEmpty, !supportsPassword(options.format, has7zCLI: sevenZip != nil) {
            throw ArchiveError.passwordUnsupported
        }
        if !options.splitVolumeSize.isEmpty, !supportsSplitVolumes(options.format, has7zCLI: sevenZip != nil) {
            throw ArchiveError.splitUnsupported
        }
        try fm.createDirectory(at: options.destinationFolder, withIntermediateDirectories: true)
        let staging = try makeStagingFolder(in: options.destinationFolder, prefix: compressStagingPrefix)
        defer { try? fm.removeItem(at: staging) }
        let output = staging.appendingPathComponent(options.archiveName)
        let names = fileArguments(sources.map(\.lastPathComponent))

        switch options.format {
        case .sevenZip:
            if let bin = sevenZip {
                var args = ["a", "-t7z", "-y", "-mx=\(options.level.rawValue)"]
                if options.level != .store {
                    args.append("-m0=\(options.method.rawValue)")
                    if !options.dictionarySize.isEmpty {
                        args.append("-md=\(options.dictionarySize)")
                    }
                    args.append(options.solidArchive ? "-ms=on" : "-ms=off")
                }
                if !options.splitVolumeSize.isEmpty {
                    args.append("-v\(options.splitVolumeSize)")
                }
                if !options.password.isEmpty {
                    args.append("-p\(options.password)")
                    if options.encryptFileNames { args.append("-mhe=on") }
                }
                if options.excludeMacMetadata {
                    args += ["-xr!.DS_Store", "-xr!._*"]
                }
                args.append(output.path)
                args += names
                try run(bin, args, cwd: parent)
            } else {
                // Built-in macOS libarchive (bsdtar) 7zip creation — works everywhere including App Sandbox.
                var optParts: [String] = []
                if options.level == .store || options.method == .copy {
                    optParts.append("7zip:compression=store")
                } else {
                    optParts.append("7zip:compression=\(options.method.bsdtar7zName)")
                    optParts.append("7zip:compression-level=\(options.level.rawValue)")
                }
                var args = ["--format", "7zip", "--options", optParts.joined(separator: ",")]
                if options.excludeMacMetadata {
                    args += ["--exclude", ".DS_Store", "--exclude", "._*"]
                }
                args += ["-cf", output.path] + names
                var env = ProcessInfo.processInfo.environment
                if options.excludeMacMetadata { env["COPYFILE_DISABLE"] = "1" }
                try run("/usr/bin/tar", args, cwd: parent, env: env)
            }

        case .zip:
            let needsAdvanced = options.level != .normal
                || !options.password.isEmpty
                || !options.splitVolumeSize.isEmpty
                || options.method == .copy
            let zipLevel = options.method == .copy ? 0 : options.level.rawValue
            if !needsAdvanced, sources.count == 1, !options.excludeMacMetadata {
                try run("/usr/bin/ditto", ["-c", "-k", "--sequesterRsrc", "--keepParent", sources[0].path, output.path])
            } else if let bin = sevenZip, !options.password.isEmpty {
                // 7-Zip makes AES-256 ZIPs; macOS's own zip only knows the weak legacy ZipCrypto.
                var args = ["a", "-tzip", "-y", "-mx=\(zipLevel)", "-mem=AES256", "-p\(options.password)"]
                if !options.splitVolumeSize.isEmpty { args.append("-v\(options.splitVolumeSize)") }
                if options.excludeMacMetadata { args += ["-xr!.DS_Store", "-xr!._*"] }
                args.append(output.path)
                args += names
                try run(bin, args, cwd: parent)
            } else {
                var args = ["-q", "-r", "-y", "-\(zipLevel)"]
                if !options.password.isEmpty { args += ["-P", options.password] }
                if !options.splitVolumeSize.isEmpty { args += ["-s", options.splitVolumeSize] }
                args.append(output.path)
                args += names
                if options.excludeMacMetadata { args += ["-x", "*.DS_Store", "*/._*", "._*"] }
                try run("/usr/bin/zip", args, cwd: parent)
            }

        case .tar, .tarGz, .tarBz2, .tarXz:
            var args: [String] = []
            if options.excludeMacMetadata {
                args += ["--exclude", ".DS_Store", "--exclude", "._*"]
            }
            var env = ProcessInfo.processInfo.environment
            if options.excludeMacMetadata { env["COPYFILE_DISABLE"] = "1" }
            let lvl = max(1, min(9, options.level.rawValue))
            switch options.format {
            case .tar:
                args += ["-cf", output.path] + names
            case .tarGz:
                env["GZIP"] = "-\(lvl)"
                args += ["-czf", output.path] + names
            case .tarBz2:
                env["BZIP2"] = "-\(lvl)"
                args += ["-cjf", output.path] + names
            case .tarXz:
                env["XZ_OPT"] = "-\(lvl)"
                args += ["-cJf", output.path] + names
            default:
                break
            }
            try run("/usr/bin/tar", args, cwd: parent, env: env)
        }

        // Split archives create `name.7z.001`… or `name.zip` + `name.z01`…; move every part into place.
        let parts = try fm.contentsOfDirectory(at: staging, includingPropertiesForKeys: nil)
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        guard !parts.isEmpty else { throw ArchiveError.toolFailed(message: "") }
        let targets = parts.map { options.destinationFolder.appendingPathComponent($0.lastPathComponent) }
        if let taken = targets.first(where: { fm.fileExists(atPath: $0.path) }) {
            throw ArchiveError.destinationExists(taken)
        }
        var placed: [URL] = []
        do {
            for (part, target) in zip(parts, targets) {
                try fm.moveItem(at: part, to: target)  // fails rather than replacing anything
                placed.append(target)
            }
        } catch {
            placed.forEach { try? fm.removeItem(at: $0) }  // only parts this call just created
            throw error
        }
        if targets.contains(where: { $0.lastPathComponent == destination.lastPathComponent }) { return destination }
        return targets[0]
    }

    // MARK: Extract

    /// Extracts the whole archive into a new hidden staging folder inside `baseDir` and returns it.
    ///
    /// Extraction only ever writes inside that new folder, so it can't overwrite the user's files
    /// (the tools themselves are run with overwrite flags). It's on the same volume as `baseDir`, so the
    /// caller can then move the results into place with the usual conflict prompts and Undo. On failure
    /// the staging folder is removed.
    static func extractToStaging(_ archive: URL, in baseDir: URL, password: String? = nil) throws -> URL {
        guard let format = ArchiveFormat.detect(for: archive) else { throw CocoaError(.fileReadCorruptFile) }
        let source = try singleFile(for: archive)
        let staging = try makeStagingFolder(in: baseDir)
        do {
            try extractAll(format: format, archive: source, into: staging, password: password)
            return staging
        } catch {
            try? FileManager.default.removeItem(at: staging)
            throw error
        }
    }

    /// Extract All: extracts into a new folder named after the archive ("Photos", "Photos (2)"…).
    static func extractToNewFolder(_ archive: URL, in baseDir: URL, password: String? = nil) throws -> URL {
        let fm = FileManager.default
        let staging = try extractToStaging(archive, in: baseDir, password: password)
        let base = ArchiveFormat.strippedBaseName(for: archive)
        let folderName = NameGenerator.uniqueName(base: base.isEmpty ? String(localized: "Archive") : base, ext: nil) {
            fm.fileExists(atPath: baseDir.appendingPathComponent($0).path)
        }
        let target = baseDir.appendingPathComponent(folderName, isDirectory: true)
        do {
            try fm.moveItem(at: staging, to: target)
        } catch {
            try? fm.removeItem(at: staging)
            throw error
        }
        return target.normalizedFolder
    }

    /// Extracts one entry into a new staging folder inside `baseDir`. Returns the staging folder and
    /// the extracted item inside it; the caller moves the item into place and removes the folder.
    static func extractEntryToStaging(archive: URL, innerPath: String, in baseDir: URL) throws -> (staging: URL, item: URL) {
        guard let format = ArchiveFormat.detect(for: archive) else { throw CocoaError(.fileReadCorruptFile) }
        let source = try singleFile(for: archive)
        let staging = try makeStagingFolder(in: baseDir)
        do {
            let isFolder = parseEntryFolderFlag(archive: archive, innerPath: innerPath)
            try extractEntry(format: format, archive: source, innerPath: innerPath, isDirectory: isFolder, into: staging,
                             password: ArchivePasswords.password(for: archive))
            let item = staging.appendingPathComponent(innerPath)
            guard FileManager.default.fileExists(atPath: item.path) else { throw CocoaError(.fileNoSuchFile) }
            return (staging, item)
        } catch {
            try? FileManager.default.removeItem(at: staging)
            throw error
        }
    }

    /// Extracts several entries of one archive into one new staging folder inside `baseDir`, in a single
    /// tool run. Returns the folder and each entry's extracted item (entries that didn't come out are left
    /// out); the caller moves the items into place and removes the folder.
    /// `entries` say which are folders (the drag already knows), so the archive's listing isn't scanned
    /// once per entry.
    static func extractEntriesToStaging(archive: URL, entries: [(path: String, isDirectory: Bool)], in baseDir: URL) throws -> (staging: URL, items: [String: URL]) {
        guard let format = ArchiveFormat.detect(for: archive) else { throw CocoaError(.fileReadCorruptFile) }
        let source = try singleFile(for: archive)
        let staging = try makeStagingFolder(in: baseDir)
        do {
            try extractEntries(format: format, archive: source, entries: entries, into: staging,
                               password: ArchivePasswords.password(for: archive))
            var items: [String: URL] = [:]
            for path in entries.map(\.path) {
                let item = staging.appendingPathComponent(path)
                if FileManager.default.fileExists(atPath: item.path) { items[path] = item }
            }
            guard !items.isEmpty else { throw CocoaError(.fileNoSuchFile) }
            return (staging, items)
        } catch {
            try? FileManager.default.removeItem(at: staging)
            throw error
        }
    }

    /// Extracts a single entry to a private temporary folder, for opening it or showing Quick Look.
    /// Like Explorer's copies of files opened from a zipped folder, the copy is read-only (Locked), so an
    /// app offers to save a duplicate somewhere else instead of saving into a folder Arbor empties.
    static func extractSingleEntry(archive: URL, innerPath: String) throws -> URL {
        guard let format = ArchiveFormat.detect(for: archive) else { throw CocoaError(.fileReadCorruptFile) }
        let fm = FileManager.default
        let workDir = previewFolder.appendingPathComponent(stableName(for: archive), isDirectory: true)
        try fm.createDirectory(at: workDir, withIntermediateDirectories: true)
        let target = workDir.appendingPathComponent(innerPath)
        PreviewCopies.clear(target)
        let isFolder = parseEntryFolderFlag(archive: archive, innerPath: innerPath)
        try extractEntry(format: format, archive: try singleFile(for: archive), innerPath: innerPath, isDirectory: isFolder, into: workDir,
                         password: ArchivePasswords.password(for: archive))
        PreviewCopies.lock(target)
        return target
    }

    /// Where entries opened or previewed from an archive, and joined split archives, are kept. Emptied
    /// at launch and quit (`removePreviewFiles`), so copies don't pile up.
    static var previewFolder: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("ArborArchivePreview", isDirectory: true)
    }

    /// Opened copies someone unlocked (and so may have edited) go to the Trash rather than being erased.
    static func removePreviewFiles() {
        ArchivePasswords.forgetAll()
        let fm = FileManager.default
        for folder in (try? fm.contentsOfDirectory(at: previewFolder, includingPropertiesForKeys: nil)) ?? []
        where !folder.lastPathComponent.hasPrefix("joined-") {
            PreviewCopies.clear(folder)
        }
        try? fm.removeItem(at: previewFolder)
        joinedLock.withLock { joined.removeAll() }
    }

    /// The same short name for the same archive in every session (Swift's `hashValue` changes per launch).
    private static func stableName(for archive: URL) -> String {
        SHA256.hash(data: Data(archive.pathKey.utf8)).prefix(10).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: Split archives

    /// Every part of a split archive in order, or nil when it isn't one: "x.7z.001", "x.7z.002"… (byte
    /// splits by 7-Zip and Arbor), or "x.zip" with "x.z01", "x.z02"… (zip's own spanned format).
    static func splitParts(of archive: URL) -> [URL]? {
        let fm = FileManager.default
        let folder = archive.deletingLastPathComponent()
        let name = archive.lastPathComponent
        if name.lowercased().hasSuffix(".001") {
            let base = String(name.dropLast(4))
            var parts: [URL] = []
            for index in 1...9999 {
                let part = folder.appendingPathComponent(base + String(format: ".%03d", index))
                guard fm.fileExists(atPath: part.path) else { break }
                parts.append(part)
            }
            return parts.isEmpty ? nil : parts
        }
        if name.lowercased().hasSuffix(".zip") {
            let base = String(name.dropLast(4))
            let first = folder.appendingPathComponent(base + ".z01")
            guard fm.fileExists(atPath: first.path) else { return nil }
            var parts: [URL] = []
            for index in 1...9999 {
                let part = folder.appendingPathComponent(base + String(format: ".z%02d", index))
                guard fm.fileExists(atPath: part.path) else { break }
                parts.append(part)
            }
            return parts + [archive]
        }
        return nil
    }

    private static let joinedLock = NSLock()
    private static var joined: [String: (stamp: String, file: URL)] = [:]

    /// The archive as one file the tools can read. A split archive is joined into the preview folder
    /// once per change of its parts (byte splits are concatenated; spanned ZIPs go through `zip -s 0`).
    static func singleFile(for archive: URL) throws -> URL {
        guard let parts = splitParts(of: archive) else { return archive }
        let stamp = parts.map { part -> String in
            var info = stat()
            stat(part.path, &info)
            return "\(info.st_mtimespec.tv_sec).\(info.st_mtimespec.tv_nsec)/\(info.st_size)"
        }.joined(separator: "|")
        let key = archive.pathKey
        if let hit = joinedLock.withLock({ joined[key] }), hit.stamp == stamp, FileManager.default.fileExists(atPath: hit.file.path) {
            return hit.file
        }
        let fm = FileManager.default
        let folder = previewFolder.appendingPathComponent("joined-" + stableName(for: archive), isDirectory: true)
        try? fm.removeItem(at: folder)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        var name = archive.lastPathComponent
        if name.lowercased().hasSuffix(".001") { name = String(name.dropLast(4)) }
        let output = folder.appendingPathComponent(name)
        if archive.lastPathComponent.lowercased().hasSuffix(".zip") {
            try run("/usr/bin/zip", ["-q", "-s", "0", archive.path, "--out", output.path])
        } else {
            guard fm.createFile(atPath: output.path, contents: nil) else { throw CocoaError(.fileWriteUnknown) }
            let writer = try FileHandle(forWritingTo: output)
            defer { try? writer.close() }
            for part in parts {
                if ArchiveCancellation.current?.isCancelled == true { throw CocoaError(.userCancelled) }
                let reader = try FileHandle(forReadingFrom: part)
                defer { try? reader.close() }
                while let chunk = try reader.read(upToCount: 8 << 20), !chunk.isEmpty { try writer.write(contentsOf: chunk) }
            }
        }
        joinedLock.withLock { joined[key] = (stamp, output) }
        return output
    }

    static let stagingPrefix = ".arbor-extract-"
    static let compressStagingPrefix = ".arbor-compress-"

    /// Creates the staging folder and returns its canonical path (symlinks such as /tmp → /private/tmp
    /// resolved), so the items listed inside it share its exact path prefix.
    static func makeStagingFolder(in baseDir: URL, prefix: String = stagingPrefix) throws -> URL {
        let staging = baseDir.appendingPathComponent(prefix + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: staging, withIntermediateDirectories: true)
        StagingRegistry.register(staging)
        guard let resolved = realpath(staging.path, nil) else { return staging }
        defer { free(resolved) }
        return URL(fileURLWithPath: String(cString: resolved), isDirectory: true)
    }

    private static func extractAll(format: ArchiveFormat, archive: URL, into target: URL, password: String?) throws {
        switch format {
        case .zip:
            if let password, !password.isEmpty, let bin = sevenZipExecutablePath() {
                // macOS's unzip can't open AES-256 ZIPs (which Arbor makes when 7-Zip is installed).
                try run(bin, ["x", "-y", "-o\(target.path)", "-p\(password)", "--", archive.path])
            } else if let password, !password.isEmpty {
                try run("/usr/bin/unzip", ["-qq", "-o", "-P", password, archive.path, "-d", target.path])
            } else {
                try run("/usr/bin/ditto", ["-x", "-k", archive.path, target.path])
            }
        case .sevenZip:
            if let bin = sevenZipExecutablePath() {
                var args = ["x", "-y", "-o\(target.path)"]
                if let password, !password.isEmpty {
                    args.append("-p\(password)")
                } else {
                    args.append("-p")
                }
                args += ["--", archive.path]
                try run(bin, args)
            } else {
                try run("/usr/bin/tar", ["-xf", archive.path, "-C", target.path])
            }
        case .tar, .tarGz, .tarBz2, .tarXz:
            try run("/usr/bin/tar", ["-xf", archive.path, "-C", target.path])
        }
    }

    /// Entry names come from the archive, so they're passed so that no tool reads one as an option
    /// or a wildcard (an entry named "-o/elsewhere" must not change where 7z extracts to).
    /// `password`: what the user gave for this archive, if anything. An encrypted entry without the
    /// right one throws `ArchiveError.passwordRequired`, so the caller can ask and try again.
    private static func extractEntry(format: ArchiveFormat, archive: URL, innerPath: String, isDirectory: Bool = false, into target: URL, password: String? = nil) throws {
        try extractEntries(format: format, archive: archive, entries: [(innerPath, isDirectory)], into: target, password: password)
    }

    /// Several entries in one run of the tool (dragging 300 entries out of a .tar.gz decompresses it once).
    /// A drag of tens of thousands of entries would pass macOS's limit on a command line's length, so the
    /// names are split over as few runs as fit.
    private static func extractEntries(format: ArchiveFormat, archive: URL, entries: [(path: String, isDirectory: Bool)], into target: URL, password: String? = nil) throws {
        for chunk in argumentChunks(entries, size: { $0.path.utf8.count }) {
            if ArchiveCancellation.current?.isCancelled == true { throw CocoaError(.userCancelled) }
            try extractEntriesInOneRun(format: format, archive: archive, entries: chunk, into: target, password: password)
        }
    }

    /// Room for names on one command line: macOS allows 1 MB (`ARG_MAX`) for the arguments and the
    /// environment together, so a quarter of it leaves plenty for both.
    static let argumentBudget = 256 * 1024

    /// `items` in order, split so each part's names (plus a pointer and terminator per name, and room for
    /// a pattern suffix) fit in `budget` bytes. An item larger than the budget gets a part of its own.
    static func argumentChunks<T>(_ items: [T], size: (T) -> Int, budget: Int = argumentBudget) -> [[T]] {
        var chunks: [[T]] = []
        var current: [T] = []
        var used = 0
        for item in items {
            let cost = size(item) + 16
            if !current.isEmpty, used + cost > budget {
                chunks.append(current)
                current = []
                used = 0
            }
            current.append(item)
            used += cost
        }
        if !current.isEmpty { chunks.append(current) }
        return chunks
    }

    private static func extractEntriesInOneRun(format: ArchiveFormat, archive: URL, entries: [(path: String, isDirectory: Bool)], into target: URL, password: String?) throws {
        let sevenZip = sevenZipExecutablePath()
        let password = password ?? ""
        let innerPaths = entries.map(\.path)
        func with7z(_ bin: String) throws {
            // 7-Zip extracts a folder entry with everything below it. An empty -p keeps it from waiting for input.
            try run(bin, ["x", "-y", "-p\(password)", "-o\(target.path)", "--", archive.path] + innerPaths)
        }
        do {
            switch format {
            case .zip:
                if !password.isEmpty, let sevenZip {
                    // macOS's unzip can't decrypt AES-256 ZIPs (which Arbor makes when 7-Zip is installed).
                    try with7z(sevenZip)
                    return
                }
                // A folder is everything below it (ZIPs often have no entry for the folder itself).
                let patterns = entries.map { $0.isDirectory ? unzipPattern($0.path) + "/*" : unzipPattern($0.path) }
                var args = ["-qq", "-o"]
                if !password.isEmpty { args += ["-P", password] }
                args += [archive.path] + patterns + ["-d", target.path]
                do {
                    try run("/usr/bin/unzip", args)
                } catch ArchiveError.toolFailed(_, let status) where status == unzipUnsupported {
                    // AES encryption or a compression method macOS's unzip lacks.
                    guard let sevenZip else {
                        throw ArchiveError.toolFailed(message: String(localized: "This ZIP file uses encryption or compression that macOS can't open. Install 7-Zip to open it."), status: status)
                    }
                    try with7z(sevenZip)
                }
            case .sevenZip:
                if let sevenZip {
                    try with7z(sevenZip)
                } else {
                    try run("/usr/bin/tar", ["-xf", archive.path, "-C", target.path, "--"] + innerPaths)
                }
            case .tar, .tarGz, .tarBz2, .tarXz:
                try run("/usr/bin/tar", ["-xf", archive.path, "-C", target.path, "--"] + innerPaths)
            }
        } catch ArchiveError.toolFailed(let message, let status) {
            if let problem = passwordProblem(status: status, message: message, hadPassword: !password.isEmpty) { throw problem }
            throw ArchiveError.toolFailed(message: message, status: status)
        }
    }

    /// unzip's exit code for "unsupported compression method or encryption" (AES ZIPs among them).
    private static let unzipUnsupported: Int32 = 81

    /// Whether a failed unzip or 7z run means the password is missing or wrong. unzip says so only through
    /// its exit code (82, or 5 with "unable to get password"); 7-Zip says "Wrong password".
    static func passwordProblem(status: Int32, message: String, hadPassword: Bool) -> ArchiveError? {
        let text = message.lowercased()
        let markers = ["unable to get password", "wrong password", "can not open encrypted", "incorrect password"]
        guard status == 82 || markers.contains(where: text.contains) else { return nil }
        return .passwordRequired(wrong: hadPassword)
    }

    /// Whether `innerPath` is a folder in the archive, from the cached listing (an entry ends in "/"
    /// or has entries below it).
    private static func parseEntryFolderFlag(archive: URL, innerPath: String) -> Bool {
        guard let format = ArchiveFormat.detect(for: archive),
              let entries = try? cachedEntries(archive: archive, format: format) else { return false }
        let path = normalizeInnerPath(innerPath)
        return entries.contains { entry in
            var name = entry.path
            while name.hasPrefix("./") { name = String(name.dropFirst(2)) }
            return name == path + "/" || name.hasPrefix(path + "/")
        }
    }

    // MARK: Browse as virtual folder

    /// Lists direct children of `innerPath` inside `archive` as `FileItem`s.
    static func listItems(in archive: URL, at innerPath: String) async throws -> [FileItem] {
        guard let format = ArchiveFormat.detect(for: archive) else { return [] }
        return try await Task.detached(priority: .userInitiated) {
            let rawEntries = try cachedEntries(archive: archive, format: format)
            let prefix = normalizeInnerPath(innerPath)
            let prefixWithSlash = prefix.isEmpty ? "" : prefix + "/"

            var folders = Set<String>()
            var files: [(name: String, fullPath: String, size: Int64)] = []

            for entry in rawEntries {
                var path = entry.path
                while path.hasPrefix("./") { path = String(path.dropFirst(2)) }
                while path.hasPrefix("/") { path = String(path.dropFirst()) }
                let isDirEntry = path.hasSuffix("/")
                if isDirEntry { path = String(path.dropLast()) }
                if path.isEmpty || path.hasPrefix("__MACOSX") || path.contains("/__MACOSX/") { continue }
                let lastComponent = (path as NSString).lastPathComponent
                if lastComponent.hasPrefix("._") { continue }
                if !prefixWithSlash.isEmpty {
                    guard path.hasPrefix(prefixWithSlash) else { continue }
                    path = String(path.dropFirst(prefixWithSlash.count))
                }
                guard !path.isEmpty else { continue }
                if let slash = path.firstIndex(of: "/") {
                    let childFolder = String(path[..<slash])
                    if !childFolder.isEmpty { folders.insert(childFolder) }
                } else if isDirEntry {
                    folders.insert(path)
                } else {
                    let full = prefixWithSlash + path
                    files.append((name: path, fullPath: full, size: entry.size))
                }
            }

            var items: [FileItem] = []
            for name in folders.sorted(by: { $0.localizedStandardCompare($1) == .orderedAscending }) {
                let full = prefixWithSlash + name
                let url = entryURL(archive: archive, innerPath: full, isDirectory: true)
                items.append(FileItem(
                    url: url,
                    name: name,
                    isDirectory: true,
                    isPackage: false,
                    isSymbolicLink: false,
                    isAlias: false,
                    isHidden: name.hasPrefix("."),
                    size: nil,
                    modified: nil,
                    created: nil,
                    kind: String(localized: "File folder"),
                    contentType: .folder,
                    linkedFolderURL: nil
                ))
            }
            for file in files {
                let ext = (file.name as NSString).pathExtension
                let type = ext.isEmpty ? nil : UTType(filenameExtension: ext)
                let kind = type?.localizedDescription ?? String(localized: "File")
                let url = entryURL(archive: archive, innerPath: file.fullPath, isDirectory: false)
                items.append(FileItem(
                    url: url,
                    name: file.name,
                    isDirectory: false,
                    isPackage: false,
                    isSymbolicLink: false,
                    isAlias: false,
                    isHidden: file.name.hasPrefix("."),
                    size: file.size,
                    modified: nil,
                    created: nil,
                    kind: kind,
                    contentType: type,
                    linkedFolderURL: nil
                ))
            }
            return items
        }.value
    }

    static func normalizeInnerPath(_ path: String) -> String {
        path.split(separator: "/").filter { !$0.isEmpty }.joined(separator: "/")
    }

    /// Recently listed archives, so clicking through folders inside a big archive doesn't re-run
    /// zipinfo/tar on the whole thing each time. An entry is reused only while the archive's size and
    /// modification date are unchanged.
    private static let listingLock = NSLock()
    private static var listingCache: [String: (stamp: String, entries: [(path: String, size: Int64)])] = [:]
    private static var listingOrder: [String] = []

    private static func cachedEntries(archive: URL, format: ArchiveFormat) throws -> [(path: String, size: Int64)] {
        // stat, not resourceValues: a URL caches its resource values, so it would keep the old date.
        var info = stat()
        guard stat(archive.path, &info) == 0 else { return try rawEntryPathsAndSizes(archive: try singleFile(for: archive), format: format) }
        let stamp = "\(info.st_mtimespec.tv_sec).\(info.st_mtimespec.tv_nsec)/\(info.st_size)/\(info.st_ino)"
        let key = archive.pathKey
        if let hit = listingLock.withLock({ listingCache[key] }), hit.stamp == stamp { return hit.entries }
        let entries = try rawEntryPathsAndSizes(archive: try singleFile(for: archive), format: format)
        listingLock.withLock {
            listingCache[key] = (stamp, entries)
            listingOrder.removeAll { $0 == key }
            listingOrder.append(key)
            while listingOrder.count > 6 { listingCache.removeValue(forKey: listingOrder.removeFirst()) }
        }
        return entries
    }

    private static func rawEntryPathsAndSizes(archive: URL, format: ArchiveFormat) throws -> [(path: String, size: Int64)] {
        switch format {
        case .zip:
            // `zipinfo -l` lines look like: "-rw-r--r--  2.1 unx     1234 bx      567 defN 26-Nov-28 01:20 path/to/file.txt"
            let out = try runOutput("/usr/bin/zipinfo", ["-l", archive.path])
            var entries: [(String, Int64)] = []
            for line in out.split(separator: "\n") {
                let s = String(line)
                guard s.hasPrefix("-") || s.hasPrefix("d") || s.hasPrefix("l") else { continue }
                let parts = s.split(separator: " ", maxSplits: 9, omittingEmptySubsequences: true)
                guard parts.count >= 10 else { continue }
                let size = Int64(parts[3]) ?? 0
                let name = String(parts[9])
                entries.append((name, size))
            }
            return entries
        case .sevenZip:
            if let bin = sevenZipExecutablePath(), let slt = try? runOutput(bin, ["l", "-slt", "-p", archive.path]) {
                return parseSevenZipSLT(slt)
            }
            return try parseTarList(archive)
        case .tar, .tarGz, .tarBz2, .tarXz:
            return try parseTarList(archive)
        }
    }

    private static func parseTarList(_ archive: URL) throws -> [(path: String, size: Int64)] {
        let out = try runOutput("/usr/bin/tar", ["-tvf", archive.path])
        var entries: [(String, Int64)] = []
        for line in out.split(separator: "\n") {
            let parts = line.split(separator: " ", maxSplits: 8, omittingEmptySubsequences: true)
            guard parts.count >= 9 else { continue }
            let size = Int64(parts[4]) ?? 0
            var name = String(parts[8])
            // `tar -tv` shows links as "name -> target" (symbolic) or "name link to target" (hard).
            if parts[0].hasPrefix("l"), let arrow = name.range(of: " -> ") {
                name = String(name[..<arrow.lowerBound])
            } else if parts[0].hasPrefix("h"), let link = name.range(of: " link to ") {
                name = String(name[..<link.lowerBound])
            }
            entries.append((name, size))
        }
        return entries
    }

    private static func parseSevenZipSLT(_ output: String) -> [(path: String, size: Int64)] {
        var entries: [(String, Int64)] = []
        var inBody = false
        var currentPath: String?
        var currentSize: Int64 = 0
        var isFolder = false

        func flush() {
            if let p = currentPath, !p.isEmpty {
                entries.append((isFolder ? p + "/" : p, currentSize))
            }
            currentPath = nil
            currentSize = 0
            isFolder = false
        }

        for rawLine in output.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = String(rawLine)
            if line == "----------" {
                inBody = true
                continue
            }
            guard inBody else { continue }
            if line.trimmingCharacters(in: .whitespaces).isEmpty {
                flush()
                continue
            }
            if line.hasPrefix("Path = ") {
                currentPath = String(line.dropFirst(7))
            } else if line.hasPrefix("Size = ") {
                currentSize = Int64(line.dropFirst(7).trimmingCharacters(in: .whitespaces)) ?? 0
            } else if line.hasPrefix("Folder = +") {
                isFolder = true
            }
        }
        flush()
        return entries
    }

    private static func run(_ executable: String, _ arguments: [String], cwd: URL? = nil, env: [String: String]? = nil) throws {
        _ = try execute(executable, arguments, cwd: cwd, env: env, captureOutput: false)
    }

    private static func runOutput(_ executable: String, _ arguments: [String]) throws -> String {
        String(decoding: try execute(executable, arguments, cwd: nil, env: nil, captureOutput: true), as: UTF8.self)
    }

    /// Runs a tool and waits for it. Cancel in the progress window (`ArchiveCancellation.current`) stops
    /// it; a failure carries what the tool printed, so the alert says why (wrong password, disk full…).
    /// The tool's error output goes to a file rather than a pipe so a chatty tool can't fill the pipe and stall.
    private static func execute(_ executable: String, _ arguments: [String], cwd: URL?, env: [String: String]?, captureOutput: Bool) throws -> Data {
        let fm = FileManager.default
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.currentDirectoryURL = cwd
        if let env { process.environment = env }
        let errorLog = fm.temporaryDirectory.appendingPathComponent("arbor-tool-\(UUID().uuidString).log")
        fm.createFile(atPath: errorLog.path, contents: nil)
        let errorHandle = try FileHandle(forWritingTo: errorLog)
        defer {
            try? errorHandle.close()
            try? fm.removeItem(at: errorLog)
        }
        process.standardError = errorHandle
        let outputPipe = captureOutput ? Pipe() : nil
        process.standardOutput = outputPipe ?? FileHandle.nullDevice
        let cancellation = ArchiveCancellation.current
        if let cancellation {
            try cancellation.launch(process)
        } else {
            try process.run()
        }
        let output = outputPipe?.fileHandleForReading.readDataToEndOfFile() ?? Data()
        process.waitUntilExit()
        cancellation?.finished(process)
        if cancellation?.isCancelled == true { throw CocoaError(.userCancelled) }
        guard process.terminationStatus == 0 else {
            let message = (try? String(contentsOf: errorLog, encoding: .utf8)) ?? ""
            throw ArchiveError.toolFailed(message: toolMessage(message), status: process.terminationStatus)
        }
        return output
    }

    /// The last few meaningful lines a tool printed, for the error alert.
    static func toolMessage(_ output: String) -> String {
        let lines = output.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("7-Zip") && !$0.hasPrefix("Copyright") }
        let text = lines.suffix(3).joined(separator: "\n")
        return text.count > 400 ? String(text.prefix(400)) + "…" : text
    }
}

/// Lets Cancel in the progress window stop the zip/tar/7z tool that's running. Set it for the work
/// with `ArchiveCancellation.$current.withValue(…)`; the archive service picks it up for every tool it runs.
final class ArchiveCancellation: @unchecked Sendable {
    @TaskLocal static var current: ArchiveCancellation?

    private let lock = NSLock()
    private var running: Process?
    private var cancelled = false

    var isCancelled: Bool { lock.withLock { cancelled } }

    func cancel() {
        lock.withLock {
            cancelled = true
            if let running, running.isRunning { running.terminate() }
        }
    }

    fileprivate func launch(_ process: Process) throws {
        try lock.withLock {
            if cancelled { throw CocoaError(.userCancelled) }
            try process.run()
            running = process
        }
    }

    fileprivate func finished(_ process: Process) {
        lock.withLock { if running === process { running = nil } }
    }
}

/// Remembers the hidden working folders and files Arbor creates next to the user's files
/// (`.arbor-extract-…`, `.arbor-compress-…`, `.arbor-rotate-…`). They're normally gone within seconds;
/// if Arbor quit or crashed in between, the next launch removes the ones still there.
enum StagingRegistry {
    static let prefixes = [ArchiveService.stagingPrefix, ArchiveService.compressStagingPrefix, ".arbor-rotate-"]
    private static let key = "ArborStagingItems"
    private static let lock = NSLock()

    static func register(_ url: URL) {
        lock.withLock {
            var paths = UserDefaults.standard.stringArray(forKey: key) ?? []
            paths.append(url.path)
            UserDefaults.standard.set(Array(paths.suffix(500)), forKey: key)
        }
    }

    /// At launch: removes leftovers. Only items whose name has one of Arbor's prefixes are touched.
    static func sweepLeftovers() {
        let paths = lock.withLock { () -> [String] in
            let paths = UserDefaults.standard.stringArray(forKey: key) ?? []
            UserDefaults.standard.removeObject(forKey: key)
            return paths
        }
        guard !paths.isEmpty else { return }
        DispatchQueue.global(qos: .utility).async {
            for path in paths {
                let name = (path as NSString).lastPathComponent
                guard prefixes.contains(where: name.hasPrefix), FileManager.default.fileExists(atPath: path) else { continue }
                try? FileManager.default.removeItem(atPath: path)
            }
        }
    }
}

/// Passwords typed for archives this session, so opening, previewing or dragging out several entries
/// asks once per archive. Kept in memory only; never written anywhere.
enum ArchivePasswords {
    private static let lock = NSLock()
    private static var byArchive: [String: String] = [:]

    static func password(for archive: URL) -> String? {
        lock.withLock { byArchive[archive.lexicalPathKey] }
    }

    static func remember(_ password: String, for archive: URL) {
        lock.withLock { byArchive[archive.lexicalPathKey] = password }
    }

    static func forget(_ archive: URL) {
        lock.withLock { byArchive[archive.lexicalPathKey] = nil }
    }

    static func forgetAll() {
        lock.withLock { byArchive.removeAll() }
    }
}

/// The copies of archive entries opened from an archive view. They're Locked, so no app saves into
/// them; one that isn't Locked any more was unlocked by someone, possibly to save changes, so it's put
/// in the Trash instead of being erased.
enum PreviewCopies {
    /// Locks every file at or below `url`.
    static func lock(_ url: URL) {
        forEachFile(at: url) { try? FileManager.default.setAttributes([.immutable: true], ofItemAtPath: $0.path) }
    }

    static func isLocked(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isUserImmutableKey]))?.isUserImmutable == true
    }

    /// Removes `url` (a copy, or a folder of copies): Locked files are erased, the rest go to the Trash.
    static func clear(_ url: URL) {
        let fm = FileManager.default
        guard fm.fileExists(atPath: url.path) else { return }
        forEachFile(at: url) { file in
            if isLocked(file) {
                try? fm.setAttributes([.immutable: false], ofItemAtPath: file.path)
            } else {
                try? fm.trashItem(at: file, resultingItemURL: nil)
            }
        }
        try? fm.removeItem(at: url)
    }

    /// Calls `body` for `url` if it's a file, or for every file below it if it's a folder.
    private static func forEachFile(at url: URL, _ body: (URL) -> Void) {
        let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
        guard values?.isDirectory == true, values?.isSymbolicLink != true else {
            if values?.isSymbolicLink != true, values != nil { body(url) }
            return
        }
        let files = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.isRegularFileKey], options: [])
        while let file = files?.nextObject() as? URL {
            if (try? file.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true { body(file) }
        }
    }
}
