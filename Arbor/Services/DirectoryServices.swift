import AppKit
import CoreServices
import UniformTypeIdentifiers

/// Reads folder contents off the main thread.
enum DirectoryLoader {
    private static func contents(at url: URL, includingPropertiesForKeys keys: [URLResourceKey], options: FileManager.DirectoryEnumerationOptions) throws -> [URL] {
        do {
            return try FileManager().contentsOfDirectory(at: url, includingPropertiesForKeys: keys, options: options)
        } catch {
            let failure = error as NSError
            let underlying = failure.userInfo[NSUnderlyingErrorKey] as? NSError ?? failure
            let resolved = url.resolvingSymlinksInPath()
            guard underlying.domain == NSPOSIXErrorDomain, underlying.code == Int(ENOTDIR), resolved.path != url.path else { throw error }
            return try FileManager().contentsOfDirectory(at: resolved, includingPropertiesForKeys: keys, options: options)
                .map { url.appendingPathComponent($0.lastPathComponent, isDirectory: $0.hasDirectoryPath) }
        }
    }

    static func load(_ url: URL, showHidden: Bool) async throws -> [FileItem] {
        let hideProtected = Preferences.shared[.hideProtectedSystemFiles]
        return try await Task.detached(priority: .userInitiated) {
            let urls = try contents(
                at: url,
                includingPropertiesForKeys: FileItem.resourceKeys,
                options: showHidden ? [] : [.skipsHiddenFiles]
            )
            return urls
                .filter { !(showHidden && hideProtected && ProtectedFiles.isProtected($0)) }
                .compactMap { FileItem(url: $0, readsTags: false) }
        }.value
    }

    /// The Finder tags of `items` (read after the folder is shown): only the items that have any,
    /// with them, by path.
    static func tags(of items: [FileItem]) async -> [String: [FinderTag]] {
        await Task.detached(priority: .utility) {
            var found: [String: [FinderTag]] = [:]
            for item in items where !Task.isCancelled {
                let tags = FinderTags.tags(for: item.url)
                if !tags.isEmpty { found[item.url.path] = tags }
            }
            return found
        }.value
    }

    /// Child folders only, sorted naturally — what the navigation tree shows.
    ///
    /// Only folders (and links that might point to folders) get a full `FileItem`; plain files are
    /// dropped after one cheap check, so expanding a folder of 10,000 photos lists 0 photos.
    /// nil when Arbor isn't allowed to list `url`, which isn't the same as having no subfolders.
    static func subfolders(of url: URL, showHidden: Bool) async -> [FileItem]? {
        let hideProtected = Preferences.shared[.hideProtectedSystemFiles]
        return await Task.detached(priority: .userInitiated) {
            let found = subfoldersNow(of: url, showHidden: showHidden, hideProtected: hideProtected)
            return found.isEmpty && isUnreadable(url) ? nil : found
        }.value
    }

    /// Whether Arbor isn't allowed to list `folder` (the sandbox, macOS privacy or ordinary permissions).
    /// Tries it, because `access` doesn't know about macOS privacy. A file or a missing folder isn't unreadable.
    static func isUnreadable(_ folder: URL) -> Bool {
        guard let dir = opendir(folder.path) else { return errno == EPERM || errno == EACCES }
        closedir(dir)
        return false
    }

    /// Synchronous form for callers already off the main thread or needing a quick, bounded list.
    static func subfoldersNow(of url: URL, showHidden: Bool, hideProtected: Bool, limit: Int = .max) -> [FileItem] {
        let keys: [URLResourceKey] = [.isDirectoryKey, .isPackageKey, .isSymbolicLinkKey, .isAliasFileKey]
        let urls = (try? contents(at: url, includingPropertiesForKeys: keys, options: showHidden ? [] : [.skipsHiddenFiles])) ?? []
        var folders: [FileItem] = []
        for child in urls {
            if showHidden && hideProtected && ProtectedFiles.isProtected(child) { continue }
            guard let values = try? child.resourceValues(forKeys: Set(keys)) else { continue }
            let mightBeFolder = (values.isDirectory == true && values.isPackage != true)
                || values.isSymbolicLink == true || values.isAliasFile == true
            guard mightBeFolder, let item = FileItem(url: child), item.isFolder else { continue }
            folders.append(item)
            if folders.count >= limit { break }
        }
        return folders.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}

/// "Hide protected operating system files": macOS bookkeeping files and the Unix folders at the top
/// of the startup disk stay hidden even when hidden items are shown.
enum ProtectedFiles {
    static let names: Set<String> = [
        ".DS_Store", ".localized", "Icon\r", ".fseventsd", ".Spotlight-V100", ".Trashes", ".TemporaryItems",
        ".DocumentRevisions-V100", ".VolumeIcon.icns", ".apdisk", ".com.apple.timemachine.donotpresent",
        ".PKInstallSandboxManager-SystemSoftware", ".vol", ".file", ".nofollow", ".resolve", ".hotfiles.btree",
    ]
    static let rootNames: Set<String> = ["bin", "sbin", "usr", "private", "cores", "dev", "etc", "tmp", "var"]

    static func isProtected(_ url: URL) -> Bool {
        let name = url.lastPathComponent
        if names.contains(name) || name.hasPrefix("._") { return true }
        return url.deletingLastPathComponent().pathKey == "/" && rootNames.contains(name)
    }

    /// Folders skipped when "Include system directories" is off.
    static var systemDirectories: [String] {
        ["/System", "/Library", "/private", "/usr", "/bin", "/sbin", "/cores", "/dev",
         FileManager.default.realHomeDirectory.appendingPathComponent("Library").pathKey]
    }
}

/// Watches one folder for entries being added, removed or renamed.
/// Opens the directory descriptor off the main thread so TCC prompts or slow mounts never stall the UI.
final class DirectoryWatcher {
    var onChange: (() -> Void)?
    private var sources: [DispatchSourceFileSystemObject] = []
    private var pending: DispatchWorkItem?
    private var generation = 0

    func watch(_ url: URL?) {
        watch(url.map { [$0] } ?? [])
    }

    /// Watches several folders as one (the Trash view lists the Trash of every drive).
    func watch(_ urls: [URL]) {
        stop()
        guard !urls.isEmpty else { return }
        generation += 1
        let expected = generation
        let paths = urls.map(\.path)
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let descriptors = paths.map { open($0, O_EVTONLY) }.filter { $0 >= 0 }
            guard !descriptors.isEmpty else { return }
            DispatchQueue.main.async {
                guard let self, self.generation == expected else {
                    descriptors.forEach { close($0) }
                    return
                }
                for descriptor in descriptors {
                    let source = DispatchSource.makeFileSystemObjectSource(
                        fileDescriptor: descriptor,
                        eventMask: [.write, .delete, .rename, .link, .extend, .attrib],
                        queue: .main
                    )
                    source.setEventHandler { [weak self] in self?.scheduleChange() }
                    source.setCancelHandler { close(descriptor) }
                    self.sources.append(source)
                    source.resume()
                }
            }
        }
    }

    func stop() {
        generation += 1
        pending?.cancel()
        pending = nil
        sources.forEach { $0.cancel() }
        sources = []
    }

    private var burstStarted: Date?

    /// Waits for 0.25 s of quiet before reporting a change. While changes keep arriving (a big paste
    /// into this folder), it still reports at most once every 1.5 s so the view keeps up without
    /// re-reading the folder on every file.
    private func scheduleChange() {
        pending?.cancel()
        let now = Date()
        if burstStarted == nil { burstStarted = now }
        let delay: TimeInterval = now.timeIntervalSince(burstStarted ?? now) > 1.5 ? 0 : 0.25
        let work = DispatchWorkItem { [weak self] in
            self?.burstStarted = nil
            self?.onChange?()
        }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    deinit { sources.forEach { $0.cancel() } }
}

/// A thread-safe cancellation flag for background work.
final class CancellationFlag: @unchecked Sendable {
    private let lock = NSLock()
    private var cancelled = false
    var isCancelled: Bool { lock.withLock { cancelled } }
    func cancel() { lock.withLock { cancelled = true } }
}

/// Parsed Explorer-style search filters: `kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `size:<100KB`, `modified:today|week|month`.
struct ParsedSearchQuery {
    enum KindFilter: String {
        case image, video, audio, pdf, document, archive, folder
    }

    enum ModifiedFilter: String {
        case today, week, month
    }

    let textQuery: String
    let kind: KindFilter?
    let extensions: [String]
    let tags: [String]
    let minSize: Int64?
    let maxSize: Int64?
    let modified: ModifiedFilter?

    var hasFilters: Bool {
        kind != nil || !extensions.isEmpty || !tags.isEmpty || minSize != nil || maxSize != nil || modified != nil
    }

    var isEmpty: Bool {
        textQuery.isEmpty && !hasFilters
    }

    static func parse(_ raw: String) -> ParsedSearchQuery {
        var textParts: [String] = []
        var kind: KindFilter?
        var extensions: [String] = []
        var tags: [String] = []
        var minSize: Int64?
        var maxSize: Int64?
        var modified: ModifiedFilter?

        for token in raw.split(whereSeparator: \.isWhitespace).map(String.init) {
            let lower = token.lowercased()
            if lower.hasPrefix("kind:") {
                let value = String(lower.dropFirst(5))
                if let parsed = parseKind(value) {
                    kind = parsed
                    continue
                }
            } else if lower.hasPrefix("ext:") {
                let value = String(lower.dropFirst(4)).trimmingCharacters(in: CharacterSet(charactersIn: "."))
                if !value.isEmpty {
                    extensions.append(value)
                    continue
                }
            } else if lower.hasPrefix("tag:") {
                let value = String(token.dropFirst(4)).trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
                if !value.isEmpty {
                    tags.append(value)
                    continue
                }
            } else if lower.hasPrefix("size:>") || lower.hasPrefix("size:>=") {
                let rawSize = lower.hasPrefix("size:>=") ? String(lower.dropFirst(7)) : String(lower.dropFirst(6))
                if let bytes = parseByteSize(rawSize) {
                    minSize = bytes
                    continue
                }
            } else if lower.hasPrefix("size:<") || lower.hasPrefix("size:<=") {
                let rawSize = lower.hasPrefix("size:<=") ? String(lower.dropFirst(7)) : String(lower.dropFirst(6))
                if let bytes = parseByteSize(rawSize) {
                    maxSize = bytes
                    continue
                }
            } else if lower.hasPrefix("modified:") {
                let value = String(lower.dropFirst(9))
                if let parsed = ModifiedFilter(rawValue: value) {
                    modified = parsed
                    continue
                }
            }
            textParts.append(token)
        }

        return ParsedSearchQuery(
            textQuery: textParts.joined(separator: " "),
            kind: kind,
            extensions: extensions,
            tags: tags,
            minSize: minSize,
            maxSize: maxSize,
            modified: modified
        )
    }

    func matchesFilters(_ item: FileItem, now: Date = Date()) -> Bool {
        if let kind {
            switch kind {
            case .folder:
                guard item.isFolder else { return false }
            case .image:
                guard item.isImageFile else { return false }
            case .video:
                guard item.contentType?.conforms(to: .movie) == true || item.contentType?.conforms(to: .video) == true else { return false }
            case .audio:
                guard item.contentType?.conforms(to: .audio) == true else { return false }
            case .pdf:
                guard item.fileExtension.lowercased() == "pdf" || item.contentType?.conforms(to: .pdf) == true else { return false }
            case .document:
                let docExts: Set<String> = ["doc", "docx", "rtf", "txt", "md", "pages", "odt", "pdf", "xls", "xlsx", "numbers", "ppt", "pptx", "key"]
                let conforms = item.contentType?.conforms(to: .text) == true || item.contentType?.conforms(to: .pdf) == true
                guard conforms || docExts.contains(item.fileExtension.lowercased()) else { return false }
            case .archive:
                guard item.isSupportedArchive else { return false }
            }
        }
        if !extensions.isEmpty {
            guard extensions.contains(item.fileExtension.lowercased()) else { return false }
        }
        if !tags.isEmpty {
            for wanted in tags {
                let w = wanted.lowercased()
                let has = item.tags.contains {
                    $0.name.lowercased() == w || $0.displayName.lowercased() == w || $0.color.canonicalName.lowercased() == w
                }
                guard has else { return false }
            }
        }
        if let minSize {
            guard !item.isFolder, let size = item.size, size >= minSize else { return false }
        }
        if let maxSize {
            guard !item.isFolder, let size = item.size, size <= maxSize else { return false }
        }
        if let modified {
            guard let date = item.modified else { return false }
            let cal = Calendar.current
            let cutoff: Date
            switch modified {
            case .today: cutoff = cal.startOfDay(for: now)
            case .week: cutoff = cal.date(byAdding: .day, value: -7, to: now) ?? now
            case .month: cutoff = cal.date(byAdding: .month, value: -1, to: now) ?? now
            }
            guard date >= cutoff else { return false }
        }
        return true
    }

    private static func parseKind(_ value: String) -> KindFilter? {
        switch value {
        case "image", "images", "photo", "photos", "picture", "pictures": return .image
        case "video", "videos", "movie", "movies": return .video
        case "audio", "music", "sound": return .audio
        case "pdf": return .pdf
        case "doc", "docs", "document", "documents": return .document
        case "zip", "archive", "archives": return .archive
        case "folder", "folders", "dir", "directory": return .folder
        default: return nil
        }
    }

    static func parseByteSize(_ raw: String) -> Int64? {
        let s = raw.trimmingCharacters(in: .whitespaces).uppercased()
        let suffixes: [(String, Double)] = [
            ("GB", 1_000_000_000), ("G", 1_000_000_000),
            ("MB", 1_000_000), ("M", 1_000_000),
            ("KB", 1_000), ("K", 1_000),
            ("B", 1),
        ]
        for (suffix, mult) in suffixes where s.hasSuffix(suffix) {
            let numStr = String(s.dropLast(suffix.count))
            if let num = Double(numStr), num >= 0 { return Int64(num * mult) }
            return nil
        }
        if let num = Double(s), num >= 0 { return Int64(num) }
        return nil
    }
}

/// Matches file names the way Explorer's search box does: substring, or wildcards (`*.txt`, `IMG_???.jpg`).
struct NameMatcher {
    let query: String
    let usesWildcards: Bool

    init(_ query: String) {
        self.query = query.trimmingCharacters(in: .whitespaces)
        usesWildcards = query.contains("*") || query.contains("?")
    }

    func matches(_ name: String) -> Bool {
        guard !query.isEmpty else { return false }
        if usesWildcards {
            return fnmatch(query, name, FNM_CASEFOLD) == 0
        }
        return name.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
}

/// What Explorer's Search tab controls.
struct SearchOptions {
    var showHidden: Bool
    var hideProtected: Bool
    var includeSystemDirectories: Bool
    var includeCompressedFiles: Bool
    var searchContents: Bool

    static var current: SearchOptions {
        let prefs = Preferences.shared
        return SearchOptions(
            showHidden: prefs.showHidden,
            hideProtected: prefs[.hideProtectedSystemFiles],
            includeSystemDirectories: prefs[.searchSystemDirectories],
            includeCompressedFiles: prefs[.searchCompressedFiles],
            searchContents: prefs[.searchFileContents]
        )
    }
}

/// Recursive search below a folder, streaming results in batches. Uses Spotlight (`MDQuery`)
/// when the folder is indexed for instant results, and falls back to filesystem enumeration
/// for unindexed locations, hidden items, or ZIP archive contents.
enum SearchService {
    static let maxContentSize = 16 * 1024 * 1024

    /// Builds a Spotlight (`MDQuery`) predicate string for Explorer's search syntax.
    static func spotlightQuery(for rawQuery: String, searchContents: Bool) -> String? {
        let matcher = NameMatcher(rawQuery)
        guard !matcher.query.isEmpty else { return nil }
        let escaped = escapeSpotlight(matcher.query, keepWildcards: matcher.usesWildcards)
        let namePattern = matcher.usesWildcards ? escaped : "*\(escaped)*"
        let nameClause = "kMDItemFSName == '\(namePattern)'cd"
        if searchContents, !matcher.usesWildcards {
            return "(\(nameClause) || kMDItemTextContent == '*\(escaped)*'cd)"
        }
        return nameClause
    }

    private static func escapeSpotlight(_ text: String, keepWildcards: Bool) -> String {
        var out = ""
        for ch in text {
            switch ch {
            case "\\", "'", "\"":
                out.append("\\")
                out.append(ch)
            case "*", "?":
                if !keepWildcards { out.append("\\") }
                out.append(ch)
            default:
                out.append(ch)
            }
        }
        return out
    }

    /// True when macOS Spotlight has metadata for this folder (excludes temp dirs and unindexed volumes).
    static func isSpotlightIndexed(_ root: URL) -> Bool {
        let path = root.standardizedFileURL.path
        if path.hasPrefix("/tmp/") || path == "/tmp" || path.hasPrefix("/private/tmp/") || path == "/private/tmp"
            || path.hasPrefix("/var/folders/") || path.hasPrefix("/private/var/folders/") {
            return false
        }
        guard let item = MDItemCreateWithURL(kCFAllocatorDefault, root as CFURL) else { return false }
        return MDItemCopyAttribute(item, kMDItemContentType) != nil
    }

    static func search(root: URL, query: String, options: SearchOptions) -> AsyncStream<[FileItem]> {
        AsyncStream { continuation in
            let flag = CancellationFlag()
            continuation.onTermination = { _ in flag.cancel() }
            DispatchQueue.global(qos: .userInitiated).async {
                let parsed = ParsedSearchQuery.parse(query)
                guard !parsed.isEmpty else {
                    continuation.finish()
                    return
                }
                let matcher = NameMatcher(parsed.textQuery)
                let skipped = options.includeSystemDirectories ? [] : ProtectedFiles.systemDirectories.filter { $0 != root.pathKey }
                var seen = Set<String>()

                // Fast path: Spotlight index (when there is a text query).
                let indexed = isSpotlightIndexed(root)
                if indexed, !parsed.textQuery.isEmpty, let predicate = spotlightQuery(for: parsed.textQuery, searchContents: options.searchContents) {
                    runSpotlight(
                        root: root,
                        predicate: predicate,
                        parsed: parsed,
                        options: options,
                        skipped: skipped,
                        flag: flag,
                        seen: &seen,
                        yield: { continuation.yield($0) }
                    )
                    // When Spotlight covers the whole query (no ZIP internals, no hidden dotfiles), we're done.
                    if !options.includeCompressedFiles && !options.showHidden {
                        continuation.finish()
                        return
                    }
                }

                if flag.isCancelled {
                    continuation.finish()
                    return
                }

                // Fallback / supplement: direct filesystem walk. After Spotlight has run, the walk only has
                // to look at what Spotlight can't see: hidden items and the insides of ZIP files.
                let supplementOnly = indexed && !parsed.textQuery.isEmpty
                let rootPrefix = root.path.hasSuffix("/") ? root.path : root.path + "/"
                var enumerationOptions: FileManager.DirectoryEnumerationOptions = [.skipsPackageDescendants]
                if !options.showHidden { enumerationOptions.insert(.skipsHiddenFiles) }
                let keys = FileItem.resourceKeys + [.fileSizeKey]
                guard let enumerator = FileManager().enumerator(
                    at: root,
                    includingPropertiesForKeys: keys,
                    options: enumerationOptions,
                    errorHandler: { _, _ in true }
                ) else {
                    continuation.finish()
                    return
                }
                var batch: [FileItem] = []
                var lastFlush = Date()
                while let url = enumerator.nextObject() as? URL {
                    if flag.isCancelled { break }
                    if !skipped.isEmpty, skipped.contains(url.pathKey) {
                        enumerator.skipDescendants()
                        continue
                    }
                    if options.showHidden, options.hideProtected, ProtectedFiles.isProtected(url) {
                        enumerator.skipDescendants()
                        continue
                    }
                    if supplementOnly {
                        let relative = url.path.hasPrefix(rootPrefix) ? String(url.path.dropFirst(rootPrefix.count)) : url.lastPathComponent
                        let hidden = relative.hasPrefix(".") || relative.contains("/.")
                        let zip = options.includeCompressedFiles && url.pathExtension.lowercased() == "zip"
                        if !(hidden && options.showHidden) && !zip { continue }
                    }
                    let key = url.pathKey
                    if seen.contains(key) { continue }
                    let textMatch = parsed.textQuery.isEmpty || matches(url, matcher: matcher, options: options)
                    if textMatch, let item = FileItem(url: url), parsed.matchesFilters(item) {
                        seen.insert(key)
                        batch.append(item)
                    }
                    if !batch.isEmpty, batch.count >= 250 || Date().timeIntervalSince(lastFlush) > 0.3 {
                        continuation.yield(batch)
                        batch = []
                        lastFlush = Date()
                    }
                }
                if !batch.isEmpty { continuation.yield(batch) }
                continuation.finish()
            }
        }
    }

    /// Runs the Spotlight query asynchronously and hands results over while it's still gathering,
    /// so the first matches show up at once instead of after the whole index has been searched.
    private static func runSpotlight(
        root: URL,
        predicate: String,
        parsed: ParsedSearchQuery,
        options: SearchOptions,
        skipped: [String],
        flag: CancellationFlag,
        seen: inout Set<String>,
        yield: ([FileItem]) -> Void
    ) {
        guard let mdQuery = MDQueryCreate(kCFAllocatorDefault, predicate as CFString, nil, nil) else { return }
        MDQuerySetSearchScope(mdQuery, [root.path] as CFArray, 0)
        // Asynchronous: results are delivered through this thread's run loop, which is spun below.
        guard MDQueryExecute(mdQuery, 0) else { return }
        defer { MDQueryStop(mdQuery) }

        var batch: [FileItem] = []
        var lastFlush = Date()
        var processed = 0

        func take(_ index: Int) {
            guard let raw = MDQueryGetResultAtIndex(mdQuery, index) else { return }
            let mdItem = Unmanaged<MDItem>.fromOpaque(raw).takeUnretainedValue()
            guard let path = MDItemCopyAttribute(mdItem, kMDItemPath) as? String else { return }
            let url = URL(fileURLWithPath: path)
            let key = url.pathKey
            if seen.contains(key) { return }
            if !skipped.isEmpty, skipped.contains(where: { key == $0 || key.hasPrefix($0 + "/") }) { return }
            if options.hideProtected, ProtectedFiles.isProtected(url) { return }
            if !options.showHidden, isPathHidden(url, below: root) { return }
            if let item = FileItem(url: url), parsed.matchesFilters(item) {
                seen.insert(key)
                batch.append(item)
            }
            if batch.count >= 250 || (!batch.isEmpty && Date().timeIntervalSince(lastFlush) > 0.25) {
                yield(batch)
                batch = []
                lastFlush = Date()
            }
        }

        while !flag.isCancelled {
            let complete = MDQueryIsGatheringComplete(mdQuery)
            // Freeze the result list while reading it; new results are appended after `processed`.
            MDQueryDisableUpdates(mdQuery)
            let count = MDQueryGetResultCount(mdQuery)
            while processed < count, !flag.isCancelled {
                take(processed)
                processed += 1
            }
            MDQueryEnableUpdates(mdQuery)
            if complete { break }
            CFRunLoopRunInMode(.defaultMode, 0.15, true)
        }
        // A final pass in case Spotlight reordered results while gathering (already-seen ones are skipped).
        if !flag.isCancelled {
            MDQueryDisableUpdates(mdQuery)
            for index in 0..<MDQueryGetResultCount(mdQuery) where !flag.isCancelled { take(index) }
        }
        if !batch.isEmpty { yield(batch) }
    }

    private static func isPathHidden(_ url: URL, below root: URL) -> Bool {
        let rootKey = root.pathKey
        var cursor = url
        while cursor.pathKey != rootKey && cursor.pathKey != "/" {
            if cursor.lastPathComponent.hasPrefix(".") { return true }
            if (try? cursor.resourceValues(forKeys: [.isHiddenKey]))?.isHidden == true { return true }
            cursor = cursor.deletingLastPathComponent()
        }
        return false
    }

    private static func matches(_ url: URL, matcher: NameMatcher, options: SearchOptions) -> Bool {
        if matcher.matches(url.lastPathComponent) { return true }
        let ext = url.pathExtension.lowercased()
        if options.includeCompressedFiles, ext == "zip" {
            return !isOnlyInCloud(url) && zipEntryNames(url).contains { matcher.matches(($0 as NSString).lastPathComponent) }
        }
        if options.searchContents, !matcher.usesWildcards, !isOnlyInCloud(url), isSearchableText(url) {
            return fileContains(url, text: matcher.query)
        }
        return false
    }

    /// Whether the file's contents are still in iCloud (or another cloud drive). Reading them would
    /// download the file, so a search looks only at the name of such a file.
    static func isOnlyInCloud(_ url: URL) -> Bool {
        var info = stat()
        return lstat(url.path, &info) == 0 && isOnlyInCloud(flags: info.st_flags)
    }

    static func isOnlyInCloud(flags: UInt32) -> Bool { flags & UInt32(SF_DATALESS) != 0 }

    static func isSearchableText(_ url: URL) -> Bool {
        guard let values = try? url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey, .contentTypeKey]),
              values.isRegularFile == true, (values.fileSize ?? 0) <= maxContentSize else { return false }
        guard let type = values.contentType else { return false }
        return type.conforms(to: .text) || type.conforms(to: .sourceCode) || type.conforms(to: .json) || type.conforms(to: .xml)
    }

    static func fileContains(_ url: URL, text: String) -> Bool {
        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { return false }
        let content = String(decoding: data, as: UTF8.self)
        return content.range(of: text, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }

    /// Entry names in a ZIP archive, read with the system's `zipinfo`.
    static func zipEntryNames(_ url: URL) -> [String] {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/zipinfo")
        process.arguments = ["-1", url.path]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        guard (try? process.run()) != nil else { return [] }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { return [] }
        return String(decoding: data, as: UTF8.self).split(separator: "\n").map(String.init)
    }
}

struct VolumeInfo: Hashable {
    let url: URL
    let name: String
    let totalCapacity: Int64
    let availableCapacity: Int64
    let isRoot: Bool
    let isEjectable: Bool
    let isNetwork: Bool
    /// For a network share, the server address it was mounted from (smb://server/share).
    var remountURL: URL? = nil
    /// A removable drive with nothing on it (for "Hide empty drives"). Read with the rest of the list.
    var isEmpty = false
    /// The file system in words ("APFS", "MS-DOS (FAT32)").
    var format: String? = nil

    var usedCapacity: Int64 { max(0, totalCapacity - availableCapacity) }

    /// The free space to show. The "important usage" figure counts what macOS can clear on demand, but it
    /// is 0 (not missing) on drives that don't have it, such as FAT32 and exFAT, so 0 means "ask the plain one".
    static func available(important: Int64?, plain: Int?) -> Int64 {
        if let important, important > 0 { return important }
        return Int64(plain ?? 0)
    }

    /// Explorer's "Type" for a drive.
    var typeDescription: String {
        if isNetwork { return String(localized: "Network Drive") }
        return isEjectable ? String(localized: "Removable Disk") : String(localized: "Local Disk")
    }

    var usedFraction: Double {
        guard totalCapacity > 0 else { return 0 }
        return Double(totalCapacity - availableCapacity) / Double(totalCapacity)
    }
}

/// Mounted drives — the "Devices and drives" section of This Mac.
/// Cached briefly and invalidated whenever volumes mount/unmount so breadcrumb updates never stall the main thread.
enum VolumeService {
    private static let keys: [URLResourceKey] = [
        .volumeLocalizedNameKey, .volumeTotalCapacityKey, .volumeAvailableCapacityKey,
        .volumeAvailableCapacityForImportantUsageKey, .volumeIsBrowsableKey, .volumeIsRootFileSystemKey,
        .volumeIsEjectableKey, .volumeIsRemovableKey, .volumeIsLocalKey, .volumeLocalizedFormatDescriptionKey,
    ]
    private static let cacheLock = NSLock()
    private static var cached: (volumes: [VolumeInfo], at: Date)?
    private static var refreshing = false
    private static let refreshQueue = DispatchQueue(label: "io.github.iebb.arbor.volumes", qos: .utility)

    private static let mountLock = NSLock()
    private static var mountPoints: Set<String>?

    /// A drive was mounted, unmounted or renamed: re-reads the list in the background and calls
    /// `completion` on the main thread when it's ready. Until then callers get the previous list.
    static func invalidateCache(completion: (() -> Void)? = nil) {
        mountLock.withLock { mountPoints = nil }
        refresh(completion: completion)
    }

    /// Whether `pathKey` (lexical form) is where a drive is mounted. Safe from any thread.
    static func isMountPoint(_ pathKey: String) -> Bool {
        mountLock.withLock {
            if mountPoints == nil {
                let urls = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: nil, options: []) ?? []
                mountPoints = Set(urls.map(\.lexicalPathKey))
            }
            return mountPoints?.contains(pathKey) ?? false
        }
    }

    /// The mounted drives with their names and free space.
    ///
    /// Reading a drive's capacity can hang for a long time on a network share whose server has gone
    /// away, so this never does it on the caller's thread once a list exists: it returns the last list
    /// and, when that is over 10 seconds old, re-reads it in the background. Only the very first call
    /// (at launch) reads synchronously. `forceRefresh` also re-reads in the background.
    static func mountedVolumes(forceRefresh: Bool = false) -> [VolumeInfo] {
        let current = cacheLock.withLock { cached }
        guard let current else {
            let volumes = readVolumes()
            cacheLock.withLock { if cached == nil { cached = (volumes, Date()) } }
            return volumes
        }
        if forceRefresh || Date().timeIntervalSince(current.at) > 10 {
            refresh(completion: nil)
        }
        return current.volumes
    }

    /// Re-reads the drive list off the main thread, one read at a time. A routine refresh (no
    /// `completion`) is skipped while one is already waiting, and posts `.arborVolumesChanged` if the set
    /// of drives changed; a mount or unmount always gets a read of its own that starts after it happened.
    private static func refresh(completion: (() -> Void)?) {
        let routine = completion == nil
        if routine {
            let start = cacheLock.withLock { () -> Bool in
                if refreshing { return false }
                refreshing = true
                return true
            }
            guard start else { return }
        }
        refreshQueue.async {
            let volumes = readVolumes()
            let previous = cacheLock.withLock { () -> [VolumeInfo]? in
                let old = cached?.volumes
                cached = (volumes, Date())
                if routine { refreshing = false }
                return old
            }
            let changed = previous.map { old in
                old.map { [$0.url, $0.name] as [AnyHashable] } != volumes.map { [$0.url, $0.name] as [AnyHashable] }
            } ?? true
            DispatchQueue.main.async {
                if let completion {
                    completion()
                } else if changed {
                    NotificationCenter.default.post(name: .arborVolumesChanged, object: nil)
                }
            }
        }
    }

    private static func readVolumes() -> [VolumeInfo] {
        let allKeys = keys + [.volumeURLForRemountingKey]
        guard let urls = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: allKeys, options: [.skipHiddenVolumes]) else { return [] }
        let volumes: [VolumeInfo] = urls.compactMap { url in
            guard let values = try? url.resourceValues(forKeys: Set(allKeys)), values.volumeIsBrowsable ?? true else { return nil }
            let available = VolumeInfo.available(
                important: values.volumeAvailableCapacityForImportantUsage, plain: values.volumeAvailableCapacity)
            let isRoot = values.volumeIsRootFileSystem ?? (url.pathKey == "/")
            let isNetwork = !(values.volumeIsLocal ?? true)
            let isEjectable = (values.volumeIsEjectable ?? false) || (values.volumeIsRemovable ?? false)
            var displayName = values.volumeLocalizedName ?? url.lastPathComponent
            #if DEBUG
            if DemoRedactor.enabled, !isRoot, !isNetwork { displayName = String(localized: "External SSD") }
            #endif
            let isEmpty = isEjectable && ((try? FileManager.default.contentsOfDirectory(
                at: url, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]))?.isEmpty ?? false)
            return VolumeInfo(
                url: url.normalizedFolder,
                name: displayName,
                totalCapacity: Int64(values.volumeTotalCapacity ?? 0),
                availableCapacity: available,
                isRoot: isRoot,
                isEjectable: isEjectable,
                isNetwork: isNetwork,
                remountURL: values.volumeURLForRemounting,
                isEmpty: isEmpty,
                format: values.volumeLocalizedFormatDescription
            )
        }
        return volumes.sorted { a, b in
            if a.isRoot != b.isRoot { return a.isRoot }
            return a.name.localizedStandardCompare(b.name) == .orderedAscending
        }
    }

    /// Drives shown on This Mac and in the tree. "Hide empty drives" hides removable drives with nothing on them.
    /// Uses the cached list, so a right-click or a tree expansion never waits on a slow or dead network drive.
    static func visibleVolumes(forceRefresh: Bool = false) -> [VolumeInfo] {
        let volumes = mountedVolumes(forceRefresh: forceRefresh)
        guard Preferences.shared[.hideEmptyDrives] else { return volumes }
        return volumes.filter { !$0.isEmpty }
    }

    /// False when `url` was on a drive that is no longer mounted. Lexical and from the cached lists, so it
    /// never touches the disk (or a network share that has gone away).
    static func isOnMountedVolume(_ url: URL) -> Bool {
        let key = url.lexicalPathKey
        guard key.hasPrefix("/Volumes/") else { return true }
        let parts = key.split(separator: "/", maxSplits: 2)
        guard parts.count >= 2 else { return true }
        return isMountPoint("/" + parts[0] + "/" + parts[1])
    }

    static func volume(containing url: URL, in volumes: [VolumeInfo]) -> VolumeInfo? {
        volumes
            .filter { url.isSameItem(as: $0.url) || url.isDescendant(of: $0.url) }
            .max { $0.url.pathKey.count < $1.url.pathKey.count }
    }
}

/// File icons and Quick Look thumbnails, cached.
/// `fastIcon(for:)` returns immediately without disk I/O; `loadIcon(for:completion:)` resolves the exact file icon asynchronously.
enum IconCache {
    private static let cache: NSCache<NSString, NSImage> = {
        let cache = NSCache<NSString, NSImage>()
        cache.countLimit = 4000
        return cache
    }()
    private static let typeCache = NSCache<NSString, NSImage>()
    private static let queue = DispatchQueue(label: "io.github.iebb.arbor.icons", qos: .userInitiated)

    static func icon(for url: URL) -> NSImage {
        if let icon = archiveEntryIcon(for: url) { return icon }
        let key = url.lexicalPathKey as NSString
        if let cached = cache.object(forKey: key) { return cached }
        let image = resolveIcon(for: url)
        cache.setObject(image, forKey: key)
        return image
    }

    static func cachedIcon(for url: URL) -> NSImage? {
        archiveEntryIcon(for: url) ?? cache.object(forKey: url.lexicalPathKey as NSString)
    }

    /// Instant zero-disk-I/O placeholder icon based on the item's UTType (or cached exact icon if ready).
    static func fastIcon(for item: FileItem) -> NSImage {
        if let cached = cachedIcon(for: item.url) { return cached }
        return icon(for: item.isFolder ? .folder : (item.contentType ?? .data))
    }

    /// An entry inside an archive isn't on disk, so its icon comes from its type.
    private static func archiveEntryIcon(for url: URL) -> NSImage? {
        guard url.scheme == ArchiveService.entryScheme, let entry = ArchiveService.parseEntryURL(url) else { return nil }
        if entry.isDirectory { return icon(for: .folder) }
        return icon(for: UTType(filenameExtension: (entry.innerPath as NSString).pathExtension) ?? .data)
    }

    private static func icon(for type: UTType) -> NSImage {
        let typeKey = type.identifier as NSString
        if let cached = typeCache.object(forKey: typeKey) { return cached }
        let image = NSWorkspace.shared.icon(for: type)
        typeCache.setObject(image, forKey: typeKey)
        return image
    }

    /// Resolves the exact file icon off the main thread and delivers it on the main queue.
    static func loadIcon(for url: URL, completion: @escaping (NSImage) -> Void) {
        if let icon = archiveEntryIcon(for: url) {
            completion(icon)
            return
        }
        let key = url.lexicalPathKey as NSString
        if let cached = cache.object(forKey: key) {
            completion(cached)
            return
        }
        queue.async {
            let image = resolveIcon(for: url)
            cache.setObject(image, forKey: key)
            DispatchQueue.main.async { completion(image) }
        }
    }

    private static func resolveIcon(for url: URL) -> NSImage {
        if let docs = FileManager.default.userFolderURL(.documentDirectory),
           url.isSameItem(as: docs),
           let clean = NSImage(contentsOfFile: "/System/Library/CoreServices/CoreTypes.bundle/Contents/Resources/DocumentsFolderIcon.icns") {
            return clean
        }
        return NSWorkspace.shared.icon(forFile: url.path)
    }

    /// Drops one file's cached icon (its picture changed).
    static func forget(_ url: URL) {
        cache.removeObject(forKey: url.lexicalPathKey as NSString)
    }

    static func invalidate() {
        cache.removeAllObjects()
        typeCache.removeAllObjects()
    }
}
