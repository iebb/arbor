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

    func testPromisesMadeTogetherShareOneExtraction() {
        let archive = URL(fileURLWithPath: "/tmp/one.tar.gz")
        let now = Date()
        let a = ArchiveDragBatch.joining(archive: archive, innerPath: "a.txt", now: now)
        let b = ArchiveDragBatch.joining(archive: archive, innerPath: "b.txt", now: now.addingTimeInterval(0.01))
        XCTAssertTrue(a === b)
        XCTAssertEqual(a.innerPaths, ["a.txt", "b.txt"])
        // A later drag, or another archive, gets its own.
        XCTAssertFalse(ArchiveDragBatch.joining(archive: archive, innerPath: "a.txt", now: now.addingTimeInterval(5)) === a)
        XCTAssertFalse(ArchiveDragBatch.joining(archive: URL(fileURLWithPath: "/tmp/two.zip"), innerPath: "a.txt", now: now) === a)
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
        let batch = paths.map { ArchiveDragBatch.joining(archive: archive, innerPath: $0) }.last!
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
}
