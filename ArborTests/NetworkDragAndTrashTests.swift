import AppKit
import XCTest
@testable import Arbor

/// Network addresses, drag rules for protected folders, archive drag-outs in one run, and watching
/// more than one folder (the Trash on every drive).
final class NetworkDragAndTrashTests: XCTestCase {
    private let fm = FileManager.default
    private var root: URL!

    override func setUpWithError() throws {
        root = fm.temporaryDirectory.appendingPathComponent("ArborNDT-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? fm.removeItem(at: root)
    }

    // MARK: Network

    func testWebDAVAddressesMountThroughHTTP() {
        XCTAssertEqual(NetworkLocations.normalizedURL("webdav://dav.example.com/files")?.absoluteString, "http://dav.example.com/files")
        XCTAssertEqual(NetworkLocations.normalizedURL("webdavs://dav.example.com/files")?.absoluteString, "https://dav.example.com/files")
        XCTAssertEqual(NetworkLocations.normalizedURL("\\\\nas\\Share")?.absoluteString, "smb://nas/Share")
    }

    func testWhatConnectingDoesForEachKindOfServer() {
        let noAFP: (String) -> Bool = { $0 != "afp" }
        func mounting(_ address: String) -> NetworkLocations.Mounting? {
            NetworkLocations.normalizedURL(address).map { NetworkLocations.mounting(for: $0, hasPlugin: noAFP) }
        }
        XCTAssertEqual(mounting("smb://nas/share"), .mount)
        XCTAssertEqual(mounting("https://dav.example.com/files"), .mount)
        XCTAssertEqual(mounting("webdav://dav.example.com"), .mount)
        XCTAssertEqual(mounting("afp://old-mac/share"), .unsupported)
        XCTAssertEqual(mounting("vnc://old-mac"), .openInApp)
    }

    func testMountFailuresSayWhy() {
        XCTAssertTrue(NetworkLocations.failureReason(status: EAUTH).contains("password"))
        XCTAssertTrue(NetworkLocations.failureReason(status: EHOSTUNREACH).contains("can't be reached"))
        XCTAssertFalse(NetworkLocations.failureReason(status: EIO).isEmpty)
        let error = NetworkLocations.connectionError(for: URL(string: "smb://nas/share")!, status: EAUTH)
        XCTAssertNotNil(error.localizedRecoverySuggestion)
    }

    // MARK: Drag rules

    func testProtectedFoldersAreCopiedButNeverMovedByADrag() {
        let both: NSDragOperation = [.copy, .move, .generic]
        // Another drive: a copy, so Documents or a USB drive can be dragged there.
        XCTAssertEqual(DragDrop.decide(mask: both, sameVolume: false, anyProtected: true), .copy)
        // The same drive would move it: refused.
        XCTAssertEqual(DragDrop.decide(mask: both, sameVolume: true, anyProtected: true), [])
        XCTAssertEqual(DragDrop.decide(mask: .generic, sameVolume: false, anyProtected: true), [])
        // ⌥ (copy only) always works.
        XCTAssertEqual(DragDrop.decide(mask: .copy, sameVolume: true, anyProtected: true), .copy)
        // Ordinary items: same drive moves, another drive copies.
        XCTAssertEqual(DragDrop.decide(mask: both, sameVolume: true, anyProtected: false), .move)
        XCTAssertEqual(DragDrop.decide(mask: both, sameVolume: false, anyProtected: false), .copy)
    }

    // MARK: Archive drag-outs

    func testPromisesOfOneDragShareOneExtraction() {
        let archive = URL(fileURLWithPath: "/tmp/one.tar.gz")
        let a = ArchiveDragBatch.joining(archive: archive, entry: ("a.txt", false))
        let b = ArchiveDragBatch.joining(archive: archive, entry: ("docs", true))
        XCTAssertTrue(a === b)
        XCTAssertEqual(a.entries.map(\.path), ["a.txt", "docs"])
        XCTAssertEqual(a.entries.map(\.isDirectory), [false, true])
        // Another archive gets its own.
        XCTAssertFalse(ArchiveDragBatch.joining(archive: URL(fileURLWithPath: "/tmp/two.zip"), entry: ("a.txt", false)) === a)
        // Once the drag has begun, the next drag (even a moment later) starts a batch of its own.
        ArchiveDragBatch.sessionBegan()
        let next = ArchiveDragBatch.joining(archive: archive, entry: ("b.txt", false))
        XCTAssertFalse(next === a)
        XCTAssertEqual(next.entries.map(\.path), ["b.txt"])
        // A drag dropped nowhere (Esc) leaves nothing for a later drag to join.
        ArchiveDragBatch.sessionBegan()
        ArchiveDragBatch.sessionEnded(operation: [])
        XCTAssertFalse(ArchiveDragBatch.joining(archive: archive, entry: ("c.txt", false)) === next)
        ArchiveDragBatch.sessionEnded(operation: [])
    }

    func testLongDragsAreSplitOverSeveralToolRuns() {
        let names = (0..<30_000).map { "folder/subfolder/a-rather-long-file-name-\($0).txt" }
        let chunks = ArchiveService.argumentChunks(names, size: { $0.utf8.count })
        XCTAssertGreaterThan(chunks.count, 1)
        XCTAssertEqual(Array(chunks.joined()), names)  // every name, in order
        for chunk in chunks {
            XCTAssertLessThanOrEqual(chunk.reduce(0) { $0 + $1.utf8.count + 16 }, ArchiveService.argumentBudget)
        }
        XCTAssertEqual(ArchiveService.argumentChunks(["a", "b"], size: { $0.utf8.count }).count, 1)
        XCTAssertEqual(ArchiveService.argumentChunks([String](), size: { $0.utf8.count }).count, 0)
        // A name bigger than the budget still gets a run of its own.
        XCTAssertEqual(ArchiveService.argumentChunks(["xx", "y"], size: { $0.utf8.count }, budget: 10).count, 2)
    }

    func testDraggingSeveralEntriesOutOfAnArchive() throws {
        let source = root.appendingPathComponent("src", isDirectory: true)
        try fm.createDirectory(at: source.appendingPathComponent("docs"), withIntermediateDirectories: true)
        for name in ["a.txt", "b.txt", "docs/c.txt"] {
            try name.write(to: source.appendingPathComponent(name), atomically: true, encoding: .utf8)
        }
        let archive = root.appendingPathComponent("drag.tar.gz")
        let tar = Process()
        tar.executableURL = URL(fileURLWithPath: "/usr/bin/tar")
        tar.currentDirectoryURL = source
        tar.arguments = ["-czf", archive.path, "a.txt", "b.txt", "docs"]
        try tar.run()
        tar.waitUntilExit()
        XCTAssertEqual(tar.terminationStatus, 0)

        let drop = root.appendingPathComponent("drop", isDirectory: true)
        try fm.createDirectory(at: drop, withIntermediateDirectories: true)
        let paths = ["a.txt", "b.txt", "docs"]
        let batch = paths.map { ArchiveDragBatch.joining(archive: archive, entry: ($0, $0 == "docs")) }.last!
        ArchiveDragBatch.sessionBegan()
        defer { ArchiveDragBatch.sessionEnded(operation: .copy) }
        for path in paths {
            try batch.write(path, to: drop.appendingPathComponent(path))
        }
        XCTAssertEqual(try String(contentsOf: drop.appendingPathComponent("a.txt"), encoding: .utf8), "a.txt")
        XCTAssertEqual(try String(contentsOf: drop.appendingPathComponent("docs/c.txt"), encoding: .utf8), "docs/c.txt")
        // The shared staging folder is gone once every entry has been placed.
        let left = try fm.contentsOfDirectory(atPath: drop.path).filter { $0.hasPrefix(".arbor") }
        XCTAssertEqual(left, [])
    }

    // MARK: Watching several folders

    func testWatcherReportsChangesInAnyWatchedFolder() throws {
        let first = root.appendingPathComponent("one", isDirectory: true)
        let second = root.appendingPathComponent("two", isDirectory: true)
        try fm.createDirectory(at: first, withIntermediateDirectories: true)
        try fm.createDirectory(at: second, withIntermediateDirectories: true)
        let watcher = DirectoryWatcher()
        let changed = expectation(description: "change in the second folder")
        watcher.onChange = { changed.fulfill() }
        watcher.watch([first, second])
        // The watcher opens the folders in the background; give it a moment before changing one.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            try? "x".write(to: second.appendingPathComponent("new.txt"), atomically: false, encoding: .utf8)
        }
        wait(for: [changed], timeout: 5)
        watcher.stop()
    }

    // MARK: Put Back records

    func testPutBackDropsTheOldestRecords() {
        XCTAssertEqual(TrashService.oldestToDrop(count: 2000), 0)
        XCTAssertEqual(TrashService.oldestToDrop(count: 2001), 501)
        XCTAssertEqual(TrashService.oldestToDrop(count: 5, limit: 3, kept: 2), 3)
    }

    func testPutBackOrderSurvivesOldRecords() {
        let keys = ["/t/a": "/a", "/t/b": "/b", "/t/c": "/c"].keys
        // Saved order kept; keys no longer recorded dropped; records from before the order was kept
        // come first, as the oldest.
        XCTAssertEqual(TrashService.reconciledOrder(["/t/c", "/gone", "/t/b", "/t/c"], keys: keys), ["/t/a", "/t/c", "/t/b"])
        XCTAssertEqual(TrashService.reconciledOrder([], keys: keys), ["/t/a", "/t/b", "/t/c"])
    }

    // MARK: Trash Arbor may not read

    func testUnreadableTrashIsNotEmpty() throws {
        let folder = root.appendingPathComponent("locked-trash", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        try fm.setAttributes([.posixPermissions: 0], ofItemAtPath: folder.path)
        defer { try? fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path) }
        XCTAssertEqual(TrashService.contents(of: folder), .unreadable)
        XCTAssertFalse(TrashService.isEmptyFolder(folder))
        XCTAssertEqual(TrashService.contents(of: root.appendingPathComponent("missing")), .empty)
    }

    // MARK: Files opened from an archive

    func testOpenedCopiesAreLockedAndClearedWithoutTheTrash() throws {
        let folder = root.appendingPathComponent("preview", isDirectory: true)
        try fm.createDirectory(at: folder.appendingPathComponent("docs"), withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("docs/report.txt")
        try "x".write(to: file, atomically: true, encoding: .utf8)
        PreviewCopies.lock(folder)
        XCTAssertTrue(PreviewCopies.isLocked(file))
        XCTAssertThrowsError(try "edited".write(to: file, atomically: false, encoding: .utf8))
        // A copy still locked is Arbor's own and is erased (unlocked first, or removal would fail).
        PreviewCopies.clear(folder)
        XCTAssertFalse(fm.fileExists(atPath: folder.path))
    }

    func testOpeningSeveralArchiveEntriesExtractsEach() throws {
        let source = root.appendingPathComponent("open-src", isDirectory: true)
        try fm.createDirectory(at: source, withIntermediateDirectories: true)
        for name in ["one.txt", "two.txt"] {
            try name.write(to: source.appendingPathComponent(name), atomically: true, encoding: .utf8)
        }
        let archive = root.appendingPathComponent("open.tar.gz")
        let tar = Process()
        tar.executableURL = URL(fileURLWithPath: "/usr/bin/tar")
        tar.currentDirectoryURL = source
        tar.arguments = ["-czf", archive.path, "one.txt", "two.txt"]
        try tar.run()
        tar.waitUntilExit()
        let first = try ArchiveService.extractSingleEntry(archive: archive, innerPath: "one.txt")
        let second = try ArchiveService.extractSingleEntry(archive: archive, innerPath: "two.txt")
        XCTAssertEqual(try String(contentsOf: first, encoding: .utf8), "one.txt")
        XCTAssertEqual(try String(contentsOf: second, encoding: .utf8), "two.txt")
        XCTAssertTrue(PreviewCopies.isLocked(first))
        // Opening it again replaces Arbor's locked copy instead of failing on it.
        XCTAssertEqual(try ArchiveService.extractSingleEntry(archive: archive, innerPath: "one.txt"), first)
        PreviewCopies.clear(first)
        PreviewCopies.clear(second)
    }
}
