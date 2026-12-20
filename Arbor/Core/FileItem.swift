import AppKit
import UniformTypeIdentifiers

/// An immutable snapshot of one file-system entry, as shown in a folder view.
///
/// Identity is the URL: two snapshots of the same file compare equal even if
/// their metadata differs, which keeps selection stable across reloads.
struct FileItem: Hashable {
    let url: URL
    let name: String
    let isDirectory: Bool
    let isPackage: Bool
    let isSymbolicLink: Bool
    let isAlias: Bool
    let isHidden: Bool
    let size: Int64?
    let modified: Date?
    let created: Date?
    let kind: String
    let contentType: UTType?
    /// For symlinks and Finder aliases that point at a folder: where to navigate.
    let linkedFolderURL: URL?
    /// Native macOS Finder tags (with color index) attached to this item.
    let tags: [FinderTag]

    init(
        url: URL,
        name: String,
        isDirectory: Bool,
        isPackage: Bool,
        isSymbolicLink: Bool,
        isAlias: Bool,
        isHidden: Bool,
        size: Int64?,
        modified: Date?,
        created: Date?,
        kind: String,
        contentType: UTType?,
        linkedFolderURL: URL?,
        tags: [FinderTag] = []
    ) {
        self.url = url
        self.name = name
        self.isDirectory = isDirectory
        self.isPackage = isPackage
        self.isSymbolicLink = isSymbolicLink
        self.isAlias = isAlias
        self.isHidden = isHidden
        self.size = size
        self.modified = modified
        self.created = created
        self.kind = kind
        self.contentType = contentType
        self.linkedFolderURL = linkedFolderURL
        self.tags = tags
    }

    // Lexical keys: Sets and dictionaries of thousands of items must not touch the disk per item.
    static func == (lhs: FileItem, rhs: FileItem) -> Bool { lhs.url.lexicalPathKey == rhs.url.lexicalPathKey }
    func hash(into hasher: inout Hasher) { hasher.combine(url.lexicalPathKey) }

    /// The same item with its Finder tags, read after the folder is first shown.
    func withTags(_ tags: [FinderTag]) -> FileItem {
        FileItem(url: url, name: name, isDirectory: isDirectory, isPackage: isPackage, isSymbolicLink: isSymbolicLink,
                 isAlias: isAlias, isHidden: isHidden, size: size, modified: modified, created: created, kind: kind,
                 contentType: contentType, linkedFolderURL: linkedFolderURL, tags: tags)
    }

    /// Something you can navigate into (folders, volumes, links to folders) — not packages like .app.
    var isFolder: Bool { folderURL != nil }
    var folderURL: URL? { (isDirectory && !isPackage) ? url : linkedFolderURL }

    var fileExtension: String { isFolder ? "" : (name as NSString).pathExtension }

    /// Explorer hides the extension of known file types unless "File name extensions" is on.
    func displayName(showExtensions: Bool) -> String {
        guard !showExtensions, !isFolder, FileItem.isKnownExtension(fileExtension) else { return name }
        let base = (name as NSString).deletingPathExtension
        return base.isEmpty ? name : base
    }

    /// True when the extension is hidden in `displayName(showExtensions:)`.
    func hidesExtension(showExtensions: Bool) -> Bool {
        displayName(showExtensions: showExtensions) != name
    }

    static func isKnownExtension(_ ext: String) -> Bool {
        guard !ext.isEmpty, let type = UTType(filenameExtension: ext) else { return false }
        return !type.isDynamic
    }

    var isZipArchive: Bool { fileExtension.lowercased() == "zip" }
    var isSupportedArchive: Bool { !isFolder && ArchiveService.isSupportedArchive(url) }
    var isImageFile: Bool { !isFolder && (contentType?.conforms(to: .image) ?? false) }
    var isArchiveEntry: Bool { url.scheme == ArchiveService.entryScheme }
}

extension FileItem {
    /// What a folder listing fetches with the names. The type and its description aren't among them:
    /// fetching them asks Launch Services once per file (10× the time of everything else), so they come
    /// from `TypeCache`, per extension, and are asked per file only when the extension can't tell.
    static let resourceKeys: [URLResourceKey] = [
        .isDirectoryKey, .isPackageKey, .isSymbolicLinkKey, .isAliasFileKey, .isHiddenKey,
        .fileSizeKey, .contentModificationDateKey, .creationDateKey,
    ]
    private static let resourceKeySet = Set(resourceKeys)
    private static let typeKeys = TypeCache.typeKeys

    /// `readsTags`: false for a folder listing, which reads the tags in a second pass
    /// (`FinderTags.tags(for:)` is a disk read per file).
    init?(url: URL, readsTags: Bool = true) {
        guard let values = try? url.resourceValues(forKeys: FileItem.resourceKeySet) else { return nil }
        let isDirectory = values.isDirectory ?? false
        let isPackage = values.isPackage ?? false
        let isLink = values.isSymbolicLink ?? false
        let isAlias = (values.isAliasFile ?? false) && !isLink
        let linked = (isLink || isAlias) ? FileItem.linkedFolder(for: url, isAlias: isAlias) : nil
        let showsAsFolder = (isDirectory && !isPackage) || linked != nil
        let type: (kind: String?, contentType: UTType?)
        if isDirectory, !isPackage, !isLink, !isAlias {
            type = (nil, .folder)
        } else if !isDirectory, !isLink, !isAlias, !url.pathExtension.isEmpty {
            type = TypeCache.type(for: url)
        } else {
            let more = try? url.resourceValues(forKeys: FileItem.typeKeys)
            type = (more?.localizedTypeDescription, more?.contentType)
        }
        let path = url.path
        self.init(
            url: url,
            name: path == "/" || path.isEmpty ? "/" : url.lastPathComponent,
            isDirectory: isDirectory,
            isPackage: isPackage,
            isSymbolicLink: isLink,
            isAlias: isAlias,
            isHidden: values.isHidden ?? false,
            size: (isDirectory || linked != nil) ? nil : values.fileSize.map(Int64.init),
            modified: values.contentModificationDate,
            created: values.creationDate,
            kind: showsAsFolder ? String(localized: "File folder") : (type.kind ?? String(localized: "File")),
            contentType: type.contentType,
            linkedFolderURL: linked,
            tags: readsTags ? FinderTags.tags(for: url) : []
        )
    }

    private static func linkedFolder(for url: URL, isAlias: Bool) -> URL? {
        let target: URL?
        if isAlias {
            target = try? URL(resolvingAliasFileAt: url, options: [.withoutUI, .withoutMounting])
        } else {
            target = url.resolvingSymlinksInPath()
        }
        guard let resolved = target,
              let values = try? resolved.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey]),
              values.isDirectory == true, values.isPackage != true else { return nil }
        // Keep symlink paths as typed (like /tmp); aliases must use their target.
        return isAlias ? resolved.normalizedFolder : url.normalizedFolder
    }
}

/// The type and its description of plain files, per extension. macOS works both out from the extension
/// alone, so the first file with an extension is asked and the rest reuse its answer (asking per file
/// costs a Launch Services lookup each). The description is the one the app that opens the type gives
/// ("Microsoft Word Document"), so the cache is cleared when Arbor becomes active or changes a default app.
enum TypeCache {
    typealias Answer = (kind: String?, contentType: UTType?)
    private static let lock = NSLock()
    private static var known: [String: Answer] = [:]
    static let typeKeys: Set<URLResourceKey> = [.localizedTypeDescriptionKey, .contentTypeKey]

    static func type(for url: URL) -> Answer {
        let key = url.pathExtension.lowercased()
        if let cached = lock.withLock({ known[key] }) { return cached }
        let values = try? url.resourceValues(forKeys: typeKeys)
        let answer: Answer = (values?.localizedTypeDescription, values?.contentType)
        // A type macOS doesn't know (a dynamic one) isn't kept: another file may still be special.
        if answer.contentType.map({ !$0.isDynamic }) == true { lock.withLock { known[key] = answer } }
        return answer
    }

    static func clear() { lock.withLock { known.removeAll() } }
}
