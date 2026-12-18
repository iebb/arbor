import Foundation
import ImageIO
import UniformTypeIdentifiers

/// One primitive change to the file system.
enum FileOp {
    case copy(URL, URL)
    case move(URL, URL)
    case trash(URL)
    case createFolder(URL)
    case createFile(URL)
    case remove(URL)
    /// Removes a folder only if it's empty (what's left of a source folder after a merge-move).
    case removeEmptyFolder(URL)
    /// Turns a picture clockwise by 90, 180 or 270 degrees (see `ImageRotator`).
    case rotate(URL, degrees: Int)

    var itemName: String {
        switch self {
        case .copy(let url, _), .move(let url, _), .trash(let url), .createFolder(let url), .createFile(let url), .remove(let url),
             .removeEmptyFolder(let url), .rotate(let url, _):
            return url.lastPathComponent
        }
    }
}

/// What an applied `FileOp` actually did — enough information to undo it.
enum FileChange {
    case copied(from: URL, to: URL)
    case moved(from: URL, to: URL)
    case trashed(original: URL, trashURL: URL?)
    case created(URL)
    case removedEmptyFolder(URL)
    case rotated(URL, degrees: Int)

    /// The operation that reverses this change (nil when it can't be undone).
    var inverse: FileOp? {
        switch self {
        case .copied(_, let to): return .trash(to)
        case .moved(let from, let to): return .move(to, from)
        case .trashed(let original, let trashURL): return trashURL.map { .move($0, original) }
        case .created(let url): return .trash(url)
        case .removedEmptyFolder(let url): return .createFolder(url)
        case .rotated(let url, let degrees): return .rotate(url, degrees: (360 - degrees) % 360)
        }
    }

    /// The item this change produced, if any (used to select pasted or created items).
    var resultURL: URL? {
        switch self {
        case .copied(_, let to), .moved(_, let to): return to
        case .created(let url): return url
        case .trashed, .removedEmptyFolder, .rotated: return nil
        }
    }

    var affectedFolders: [URL] {
        switch self {
        case .copied(let from, let to), .moved(let from, let to): return [from.parentFolder, to.parentFolder]
        case .trashed(let original, _): return [original.parentFolder]
        case .created(let url), .removedEmptyFolder(let url), .rotated(let url, _): return [url.parentFolder]
        }
    }
}

/// Applies `FileOp`s synchronously. Safe to use from any thread with its own `FileManager`.
///
/// Copies (and moves to another drive) go through `copyfile`, which reports bytes as it goes, so a
/// running `OperationProgress` can show speed and time left, pause, and cancel mid-file. A cancelled
/// or failed copy removes what it had written; it never touches an item that was already there.
struct FileOpEngine {
    let fileManager: FileManager
    var progress: OperationProgress? = nil

    func apply(_ op: FileOp) throws -> FileChange? {
        switch op {
        case let .copy(source, destination):
            try FileCopier(progress: progress).copy(source, to: destination)
            return .copied(from: source, to: destination)
        case let .move(source, destination):
            let parent = destination.deletingLastPathComponent()
            if !fileManager.fileExists(atPath: parent.path) {
                try fileManager.createDirectory(at: parent, withIntermediateDirectories: true)
            }
            // A rename on the same drive; RENAME_EXCL refuses to replace anything at the destination.
            if renamex_np(source.path, destination.path, UInt32(RENAME_EXCL)) == 0 {
                return .moved(from: source, to: destination)
            }
            var code = errno
            if code == ENOTSUP || code == EINVAL {
                // FAT, exFAT and many network shares can't rename exclusively: check, then rename.
                let taken = fileManager.fileExists(atPath: destination.path) || (try? fileManager.destinationOfSymbolicLink(atPath: destination.path)) != nil
                guard !taken else { throw FileOpEngine.error(EEXIST, path: destination.path, source: source.path) }
                if rename(source.path, destination.path) == 0 { return .moved(from: source, to: destination) }
                code = errno
            }
            guard code == EXDEV else { throw FileOpEngine.error(code, path: destination.path, source: source.path) }
            // Another drive: copy with progress, then remove the original.
            try FileCopier(progress: progress).copy(source, to: destination)
            try fileManager.removeItem(at: source)
            return .moved(from: source, to: destination)
        case let .trash(url):
            var resulting: NSURL?
            try fileManager.trashItem(at: url, resultingItemURL: &resulting)
            return .trashed(original: url, trashURL: resulting as URL?)
        case let .createFolder(url):
            try fileManager.createDirectory(at: url, withIntermediateDirectories: false)
            return .created(url)
        case let .createFile(url):
            guard fileManager.createFile(atPath: url.path, contents: Data()) else {
                throw CocoaError(.fileWriteUnknown, userInfo: [NSFilePathErrorKey: url.path])
            }
            return .created(url)
        case let .remove(url):
            try fileManager.removeItem(at: url)
            return nil
        case let .removeEmptyFolder(url):
            let leftovers = (try? fileManager.contentsOfDirectory(atPath: url.path)) ?? []
            // Finder's .DS_Store doesn't count as content.
            guard leftovers.allSatisfy({ $0 == ".DS_Store" }) else { return nil }
            try fileManager.removeItem(at: url)
            return .removedEmptyFolder(url)
        case let .rotate(url, degrees):
            try ImageRotator.rotate(url, degrees: degrees)
            return .rotated(url, degrees: degrees)
        }
    }

    /// Whether items on this drive can go to a Trash. Network shares have none (Finder deletes them
    /// immediately); on local drives the Trash folder is found or created as Finder would.
    static func volumeHasTrash(_ url: URL) -> Bool {
        if (try? url.resourceValues(forKeys: [.volumeIsLocalKey]))?.volumeIsLocal == false { return false }
        // The lookup needs a folder on the drive; given a file it fails with "Not a directory".
        var isDirectory: ObjCBool = false
        let folder = FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue ? url : url.deletingLastPathComponent()
        return (try? FileManager.default.url(for: .trashDirectory, in: .userDomainMask, appropriateFor: folder, create: true)) != nil
    }

    /// True when moving `source` to `destination` crosses drives (so it's a copy, not a rename).
    static func isCrossVolume(_ source: URL, _ destination: URL) -> Bool {
        var folder = destination.deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: folder.path), folder.path != "/" {
            folder = folder.deletingLastPathComponent()
        }
        let key: Set<URLResourceKey> = [.volumeIdentifierKey]
        guard let a = (try? source.resourceValues(forKeys: key))?.volumeIdentifier,
              let b = (try? folder.resourceValues(forKeys: key))?.volumeIdentifier else { return false }
        return !(a as AnyObject).isEqual(b)
    }

    /// Turns a POSIX error into the Cocoa error macOS alerts describe best.
    static func error(_ code: Int32, path: String, source: String? = nil) -> Error {
        var info: [String: Any] = [NSFilePathErrorKey: path]
        if let source { info[NSURLErrorKey] = URL(fileURLWithPath: source) }
        switch code {
        case EEXIST, ENOTEMPTY: return CocoaError(.fileWriteFileExists, userInfo: info)
        case ENOENT: return CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: source ?? path])
        case EACCES, EPERM: return CocoaError(.fileWriteNoPermission, userInfo: info)
        case ENOSPC, EDQUOT: return CocoaError(.fileWriteOutOfSpace, userInfo: info)
        case EROFS: return CocoaError(.fileWriteVolumeReadOnly, userInfo: info)
        case ECANCELED: return CocoaError(.userCancelled)
        default: return NSError(domain: NSPOSIXErrorDomain, code: Int(code), userInfo: info)
        }
    }
}

/// Copies one file or folder with `copyfile` (cloning on APFS where possible), feeding byte and
/// item counts to an `OperationProgress` and honouring its Pause and Cancel.
struct FileCopier {
    var progress: OperationProgress?

    private final class Context {
        let progress: OperationProgress?
        var bytesThisFile: Int64 = 0
        var failure: Int32 = 0
        var cancelled = false
        init(progress: OperationProgress?) { self.progress = progress }
    }

    func copy(_ source: URL, to destination: URL) throws {
        let fm = FileManager.default
        // Never write into something that's already there (copyfile would merge into a folder).
        if fm.fileExists(atPath: destination.path) || (try? destination.checkResourceIsReachable()) == true
            || (try? fm.destinationOfSymbolicLink(atPath: destination.path)) != nil {
            throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: destination.path])
        }
        let context = Context(progress: progress)
        let state = copyfile_state_alloc()
        defer { copyfile_state_free(state) }
        let callback: copyfile_callback_t = { what, stage, state, src, _, ctx in
            guard let ctx else { return COPYFILE_CONTINUE }
            let context = Unmanaged<Context>.fromOpaque(ctx).takeUnretainedValue()
            if let progress = context.progress {
                if !progress.waitWhilePaused() { context.cancelled = true }
            }
            if context.cancelled { return COPYFILE_QUIT }
            switch (Int32(what), Int32(stage)) {
            case (COPYFILE_COPY_DATA, COPYFILE_PROGRESS):
                var copied: off_t = 0
                copyfile_state_get(state, UInt32(COPYFILE_STATE_COPIED), &copied)
                let copiedBytes = Int64(copied)
                if copiedBytes < context.bytesThisFile { context.bytesThisFile = 0 }
                context.progress?.addBytes(copiedBytes - context.bytesThisFile)
                context.bytesThisFile = copiedBytes
            case (COPYFILE_RECURSE_FILE, COPYFILE_START):
                context.bytesThisFile = 0
                if let src { context.progress?.setCurrentName((String(cString: src) as NSString).lastPathComponent) }
            case (COPYFILE_RECURSE_FILE, COPYFILE_FINISH):
                // Cloned files report no data progress; count what's left of this one.
                if let src, let size = try? FileManager.default.attributesOfItem(atPath: String(cString: src))[.size] as? Int64,
                   size > context.bytesThisFile {
                    context.progress?.addBytes(size - context.bytesThisFile)
                }
                context.bytesThisFile = 0
                context.progress?.addItems(1)
            case (_, COPYFILE_ERR):
                // Stop the whole copy instead of silently skipping a file.
                context.failure = errno == 0 ? EIO : errno
                return COPYFILE_QUIT
            default:
                break
            }
            return COPYFILE_CONTINUE
        }
        let unmanaged = Unmanaged.passRetained(context)
        defer { unmanaged.release() }
        copyfile_state_set(state, UInt32(COPYFILE_STATE_STATUS_CB), unsafeBitCast(callback, to: UnsafeRawPointer.self))
        copyfile_state_set(state, UInt32(COPYFILE_STATE_STATUS_CTX), unmanaged.toOpaque())
        let flags = copyfile_flags_t(COPYFILE_CLONE | COPYFILE_ALL | COPYFILE_RECURSIVE | COPYFILE_EXCL | COPYFILE_NOFOLLOW_SRC)
        let rc = copyfile(source.path, destination.path, state, flags)
        let code = errno
        if context.cancelled || context.progress?.isCancelled == true {
            try? fm.removeItem(at: destination)
            throw CocoaError(.userCancelled)
        }
        if rc != 0 || context.failure != 0 {
            try? fm.removeItem(at: destination)
            throw FileOpEngine.error(context.failure != 0 ? context.failure : code, path: destination.path, source: source.path)
        }
        // A single file has no per-file callbacks: count it now (and any bytes a clone didn't report).
        let isFolder = (try? source.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])).map { $0.isDirectory == true && $0.isSymbolicLink != true } ?? false
        if !isFolder {
            if let size = (try? source.resourceValues(forKeys: [.fileSizeKey]))?.fileSize, Int64(size) > context.bytesThisFile {
                context.progress?.addBytes(Int64(size) - context.bytesThisFile)
            }
            context.progress?.addItems(1)
        }
    }
}

/// A thread-safe progress record shared between a background operation and its progress window.
///
/// The operation sets the totals once it has measured the work (`phase` goes from `.calculating`
/// to `.working`), then reports items and bytes as they finish. The window reads `snapshot`, and
/// its Pause / Cancel buttons call `pause()`, `resume()` and `cancel()`.
final class OperationProgress: @unchecked Sendable {
    enum Phase { case calculating, working }

    struct Snapshot {
        var phase: Phase
        var currentName: String
        var itemsDone: Int
        var itemsTotal: Int
        var bytesDone: Int64
        var bytesTotal: Int64
        var isPaused: Bool
        var isCancelled: Bool

        /// 0…1. Bytes when there are any to copy (renames and deletes finish instantly), otherwise items.
        var fraction: Double {
            let value: Double
            if bytesTotal > 0 {
                value = Double(bytesDone) / Double(bytesTotal)
            } else if itemsTotal > 0 {
                value = Double(itemsDone) / Double(itemsTotal)
            } else {
                value = 0
            }
            return min(max(value, 0), 1)
        }

        var itemsRemaining: Int { max(itemsTotal - itemsDone, 0) }
        var bytesRemaining: Int64 { max(bytesTotal - bytesDone, 0) }
    }

    private let lock = NSLock()
    private var state: Snapshot

    init(total: Int) {
        state = Snapshot(phase: .calculating, currentName: "", itemsDone: 0, itemsTotal: total, bytesDone: 0, bytesTotal: 0, isPaused: false, isCancelled: false)
    }

    var snapshot: Snapshot { lock.withLock { state } }
    var isCancelled: Bool { lock.withLock { state.isCancelled } }

    func cancel() { lock.withLock { state.isCancelled = true; state.isPaused = false } }
    func pause() { lock.withLock { if !state.isCancelled { state.isPaused = true } } }
    func resume() { lock.withLock { state.isPaused = false } }

    /// Blocks the calling (background) thread while paused. Returns false once cancelled.
    func waitWhilePaused() -> Bool {
        while true {
            let (paused, cancelled) = lock.withLock { (state.isPaused, state.isCancelled) }
            if cancelled { return false }
            if !paused { return true }
            usleep(100_000)
        }
    }

    func setTotals(items: Int, bytes: Int64) {
        lock.withLock {
            state.itemsTotal = items
            state.bytesTotal = bytes
            state.phase = .working
        }
    }

    func setCurrentName(_ name: String) { lock.withLock { state.currentName = name } }
    func addBytes(_ count: Int64) { guard count > 0 else { return }; lock.withLock { state.bytesDone += count } }
    func addItems(_ count: Int) { lock.withLock { state.itemsDone += count } }

    /// Snaps the counters to known totals after a step (a rename finishes many items at once).
    func settle(itemsDone: Int, bytesDone: Int64) {
        lock.withLock {
            state.itemsDone = max(state.itemsDone, itemsDone)
            state.bytesDone = max(state.bytesDone, bytesDone)
        }
    }

    /// Measures `ops` (files and bytes to copy) so the window can show items remaining and speed.
    /// Returns each op's item and byte count; same-drive moves count their items but no bytes.
    static func measure(_ ops: [FileOp], cancelled: () -> Bool) -> [(items: Int, bytes: Int64)] {
        ops.map { op in
            if cancelled() { return (1, 0) }
            switch op {
            case let .copy(source, _):
                return tally(source, includeBytes: true)
            case let .move(source, destination):
                return tally(source, includeBytes: FileOpEngine.isCrossVolume(source, destination))
            case let .trash(url), let .remove(url):
                return (tally(url, includeBytes: false).items, 0)
            default:
                return (1, 0)
            }
        }
    }

    private static func tally(_ url: URL, includeBytes: Bool) -> (items: Int, bytes: Int64) {
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey]
        guard let values = try? url.resourceValues(forKeys: keys) else { return (1, 0) }
        guard values.isDirectory == true, values.isSymbolicLink != true else {
            return (1, includeBytes ? Int64(values.fileSize ?? 0) : 0)
        }
        var items = 0
        var bytes: Int64 = 0
        let enumerator = FileManager().enumerator(at: url, includingPropertiesForKeys: Array(keys), options: [], errorHandler: { _, _ in true })
        while let child = enumerator?.nextObject() as? URL {
            guard let v = try? child.resourceValues(forKeys: keys), !(v.isDirectory == true && v.isSymbolicLink != true) else { continue }
            items += 1
            if includeBytes { bytes += Int64(v.fileSize ?? 0) }
        }
        return (max(items, 1), bytes)
    }
}

extension FileOp: Equatable {}

/// Rotate right / Rotate left, as Explorer does for pictures.
///
/// JPEG, HEIC and TIFF photos are turned by changing their orientation tag only: the picture data is
/// copied as it is, so nothing is re-compressed and quality never drops however often it's rotated.
/// Other formats (PNG, GIF, BMP…) are redrawn with `sips`, which is lossless for them. The new file is
/// written next to the original and swapped in, so a failure leaves the picture as it was.
enum ImageRotator {
    private static let taggedTypes: [UTType] = [.jpeg, .heic, .heif, .tiff]
    private static let redrawnTypes: [UTType] = [.png, .bmp, .gif]

    /// Formats Rotate is offered for. SVG, RAW camera files, WebP, icons and PDFs aren't: they'd fail or
    /// lose data. (An animated GIF is refused when it's rotated, since telling needs to read the file.)
    static func canRotate(_ type: UTType?) -> Bool {
        guard let type else { return false }
        return (taggedTypes + redrawnTypes).contains(where: type.conforms(to:)) && !type.conforms(to: .rawImage)
    }

    static func rotate(_ url: URL, degrees: Int) throws {
        let turns = ((degrees % 360) + 360) % 360 / 90
        guard turns > 0 else { return }
        let type = (try? url.resourceValues(forKeys: [.contentTypeKey]))?.contentType
        guard canRotate(type), let type else {
            throw CocoaError(.fileWriteUnsupportedScheme, userInfo: [
                NSFilePathErrorKey: url.path,
                NSLocalizedDescriptionKey: String(localized: "This kind of picture can't be rotated."),
            ])
        }
        if type.conforms(to: .gif), let source = CGImageSourceCreateWithURL(url as CFURL, nil), CGImageSourceGetCount(source) > 1 {
            throw CocoaError(.fileWriteUnsupportedScheme, userInfo: [
                NSFilePathErrorKey: url.path,
                NSLocalizedDescriptionKey: String(localized: "Animated pictures can't be rotated without losing the animation."),
            ])
        }
        if taggedTypes.contains(where: type.conforms(to:)) {
            try rotateByOrientationTag(url, turns: turns)
        } else {
            try rotateWithSips(url, degrees: turns * 90)
        }
    }

    /// EXIF orientation after turning a picture 90° clockwise (1…8; 2, 4, 5 and 7 are mirrored).
    static func orientation(_ value: Int, turnedClockwise turns: Int) -> Int {
        let clockwise = [1: 6, 6: 3, 3: 8, 8: 1, 2: 7, 7: 4, 4: 5, 5: 2]
        var result = (1...8).contains(value) ? value : 1
        for _ in 0..<(turns % 4) { result = clockwise[result] ?? 1 }
        return result
    }

    private static func rotateByOrientationTag(_ url: URL, turns: Int) throws {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil), let type = CGImageSourceGetType(source) else {
            throw CocoaError(.fileReadCorruptFile, userInfo: [NSFilePathErrorKey: url.path])
        }
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let current = properties?[kCGImagePropertyOrientation] as? Int ?? 1
        let next = orientation(current, turnedClockwise: turns)
        let temp = url.deletingLastPathComponent().appendingPathComponent(".arbor-rotate-\(UUID().uuidString)-" + url.lastPathComponent)
        StagingRegistry.register(temp)
        defer { try? FileManager.default.removeItem(at: temp) }
        // The destination is written and released (closing the new file) before it's swapped in.
        try autoreleasepool {
            guard let destination = CGImageDestinationCreateWithURL(temp as CFURL, type, 1, nil) else {
                throw CocoaError(.fileWriteUnknown, userInfo: [NSFilePathErrorKey: url.path])
            }
            let metadata = CGImageMetadataCreateMutable()
            CGImageMetadataSetValueMatchingImageProperty(metadata, kCGImagePropertyTIFFDictionary, kCGImagePropertyTIFFOrientation, next as CFNumber)
            let options: [CFString: Any] = [kCGImageDestinationMetadata: metadata, kCGImageDestinationMergeMetadata: true]
            var error: Unmanaged<CFError>?
            guard CGImageDestinationCopyImageSource(destination, source, options as CFDictionary, &error) else {
                throw (error?.takeRetainedValue() as Error?) ?? CocoaError(.fileWriteUnknown, userInfo: [NSFilePathErrorKey: url.path])
            }
        }
        try swapIn(temp, for: url)
    }

    private static func rotateWithSips(_ url: URL, degrees: Int) throws {
        let temp = url.deletingLastPathComponent().appendingPathComponent(".arbor-rotate-\(UUID().uuidString)-" + url.lastPathComponent)
        StagingRegistry.register(temp)
        defer { try? FileManager.default.removeItem(at: temp) }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/sips")
        process.arguments = ["-r", "\(degrees)", url.path, "--out", temp.path]
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0, FileManager.default.fileExists(atPath: temp.path) else {
            throw CocoaError(.fileWriteUnknown, userInfo: [NSFilePathErrorKey: url.path])
        }
        try swapIn(temp, for: url)
    }

    /// Puts the rewritten picture in place of the original in one step, keeping the original's
    /// permissions, dates, tags and other extended attributes.
    private static func swapIn(_ temp: URL, for url: URL) throws {
        _ = copyfile(url.path, temp.path, nil, copyfile_flags_t(COPYFILE_SECURITY | COPYFILE_XATTR))
        if let created = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.creationDate] {
            try? FileManager.default.setAttributes([.creationDate: created], ofItemAtPath: temp.path)
        }
        guard rename(temp.path, url.path) == 0 else {
            throw CocoaError(.fileWriteUnknown, userInfo: [NSFilePathErrorKey: url.path, NSUnderlyingErrorKey: NSError(domain: NSPOSIXErrorDomain, code: Int(errno))])
        }
    }
}
