import AppKit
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
        let lower = url.lastPathComponent.lowercased()
        if lower.hasSuffix(".tar.gz") || lower.hasSuffix(".tgz") { return .tarGz }
        if lower.hasSuffix(".tar.bz2") || lower.hasSuffix(".tbz2") || lower.hasSuffix(".tbz") { return .tarBz2 }
        if lower.hasSuffix(".tar.xz") || lower.hasSuffix(".txz") { return .tarXz }
        if lower.hasSuffix(".tar") { return .tar }
        if lower.hasSuffix(".7z") { return .sevenZip }
        if lower.hasSuffix(".zip") { return .zip }
        return nil
    }

    static func strippedBaseName(for url: URL) -> String {
        let name = url.lastPathComponent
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

    var errorDescription: String? {
        switch self {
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
        let archiveName = NameGenerator.uniqueName(base: baseName.isEmpty ? "Archive" : baseName, ext: format.fileExtension) {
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

    /// Advanced 7-Zip–style compression supporting format, level, method, dictionary, solid mode,
    /// split volumes, password encryption, and macOS metadata exclusion.
    static func compress(_ sources: [URL], options: ArchiveCompressionOptions) throws -> URL {
        guard let first = sources.first else { throw CocoaError(.fileNoSuchFile) }
        let parent = first.parentFolder
        let destination = options.destinationURL
        let fm = FileManager.default
        // Never delete what's already there: the caller asks the user and trashes it (undoably) first.
        // zip would also silently *add to* an existing archive instead of replacing it.
        try checkDestination(destination, sources: sources)
        try fm.createDirectory(at: options.destinationFolder, withIntermediateDirectories: true)
        let names = fileArguments(sources.map(\.lastPathComponent))
        let sevenZip = sevenZipExecutablePath()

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
                args.append(destination.path)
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
                args += ["-cf", destination.path] + names
                var env = ProcessInfo.processInfo.environment
                if options.excludeMacMetadata { env["COPYFILE_DISABLE"] = "1" }
                try run("/usr/bin/tar", args, cwd: parent, env: env)
            }

        case .zip:
            let needsAdvanced = options.level != .normal
                || !options.password.isEmpty
                || !options.splitVolumeSize.isEmpty
                || options.method == .copy
            if !needsAdvanced, sources.count == 1, !options.excludeMacMetadata {
                try run("/usr/bin/ditto", ["-c", "-k", "--sequesterRsrc", "--keepParent", sources[0].path, destination.path])
            } else if let bin = sevenZip, !options.password.isEmpty, options.encryptFileNames {
                var args = ["a", "-tzip", "-y", "-mx=\(options.level.rawValue)", "-mem=AES256", "-p\(options.password)"]
                if !options.splitVolumeSize.isEmpty { args.append("-v\(options.splitVolumeSize)") }
                if options.excludeMacMetadata { args += ["-xr!.DS_Store", "-xr!._*"] }
                args.append(destination.path)
                args += names
                try run(bin, args, cwd: parent)
            } else {
                let zipLevel = options.method == .copy ? 0 : options.level.rawValue
                var args = ["-q", "-r", "-y", "-\(zipLevel)"]
                if !options.password.isEmpty { args += ["-P", options.password] }
                if !options.splitVolumeSize.isEmpty { args += ["-s", options.splitVolumeSize] }
                args.append(destination.path)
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
                args += ["-cf", destination.path] + names
            case .tarGz:
                env["GZIP"] = "-\(lvl)"
                args += ["-czf", destination.path] + names
            case .tarBz2:
                env["BZIP2"] = "-\(lvl)"
                args += ["-cjf", destination.path] + names
            case .tarXz:
                env["XZ_OPT"] = "-\(lvl)"
                args += ["-cJf", destination.path] + names
            default:
                break
            }
            try run("/usr/bin/tar", args, cwd: parent, env: env)
        }

        // Split archives create `name.7z.001` or `name.zip` + `.z01`; return the first created file if exact path isn't present.
        if !fm.fileExists(atPath: destination.path) {
            let firstPart = URL(fileURLWithPath: destination.path + ".001")
            if fm.fileExists(atPath: firstPart.path) { return firstPart }
        }
        return destination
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
        let staging = try makeStagingFolder(in: baseDir)
        do {
            try extractAll(format: format, archive: archive, into: staging, password: password)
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
        let folderName = NameGenerator.uniqueName(base: base.isEmpty ? "Archive" : base, ext: nil) {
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
        let staging = try makeStagingFolder(in: baseDir)
        do {
            try extractEntry(format: format, archive: archive, innerPath: innerPath, into: staging)
            let item = staging.appendingPathComponent(innerPath)
            guard FileManager.default.fileExists(atPath: item.path) else { throw CocoaError(.fileNoSuchFile) }
            return (staging, item)
        } catch {
            try? FileManager.default.removeItem(at: staging)
            throw error
        }
    }

    /// Extracts a single entry to a private temporary folder, for opening it or showing Quick Look.
    static func extractSingleEntry(archive: URL, innerPath: String) throws -> URL {
        guard let format = ArchiveFormat.detect(for: archive) else { throw CocoaError(.fileReadCorruptFile) }
        let fm = FileManager.default
        let workDir = fm.temporaryDirectory.appendingPathComponent("ArborArchivePreview/\(abs(archive.pathKey.hashValue))", isDirectory: true)
        try fm.createDirectory(at: workDir, withIntermediateDirectories: true)
        try extractEntry(format: format, archive: archive, innerPath: innerPath, into: workDir)
        return workDir.appendingPathComponent(innerPath)
    }

    static let stagingPrefix = ".arbor-extract-"

    /// Creates the staging folder and returns its canonical path (symlinks such as /tmp → /private/tmp
    /// resolved), so the items listed inside it share its exact path prefix.
    private static func makeStagingFolder(in baseDir: URL) throws -> URL {
        let staging = baseDir.appendingPathComponent(stagingPrefix + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: staging, withIntermediateDirectories: true)
        guard let resolved = realpath(staging.path, nil) else { return staging }
        defer { free(resolved) }
        return URL(fileURLWithPath: String(cString: resolved), isDirectory: true)
    }

    private static func extractAll(format: ArchiveFormat, archive: URL, into target: URL, password: String?) throws {
        switch format {
        case .zip:
            if let password, !password.isEmpty {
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
    private static func extractEntry(format: ArchiveFormat, archive: URL, innerPath: String, into target: URL) throws {
        switch format {
        case .zip:
            try run("/usr/bin/unzip", ["-qq", "-o", archive.path, unzipPattern(innerPath), "-d", target.path])
        case .sevenZip:
            if let bin = sevenZipExecutablePath() {
                try run(bin, ["x", "-y", "-p", "-o\(target.path)", "--", archive.path, innerPath])
            } else {
                try run("/usr/bin/tar", ["-xf", archive.path, "-C", target.path, "--", innerPath])
            }
        case .tar, .tarGz, .tarBz2, .tarXz:
            try run("/usr/bin/tar", ["-xf", archive.path, "-C", target.path, "--", innerPath])
        }
    }

    // MARK: Browse as virtual folder

    /// Lists direct children of `innerPath` inside `archive` as `FileItem`s.
    static func listItems(in archive: URL, at innerPath: String) async throws -> [FileItem] {
        guard let format = ArchiveFormat.detect(for: archive) else { return [] }
        return try await Task.detached(priority: .userInitiated) {
            let rawEntries = try rawEntryPathsAndSizes(archive: archive, format: format)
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
            let name = String(parts[8])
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
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.currentDirectoryURL = cwd
        if let env { process.environment = env }
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            throw CocoaError(.fileWriteUnknown)
        }
    }

    private static func runOutput(_ executable: String, _ arguments: [String]) throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw CocoaError(.fileReadCorruptFile) }
        return String(decoding: data, as: UTF8.self)
    }
}
