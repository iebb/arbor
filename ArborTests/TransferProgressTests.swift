import XCTest
@testable import Arbor

/// The copy engine behind Explorer's progress dialog, the batched \"Replace or Skip Files\" question,
/// and Undo / Redo running in the background.
final class TransferProgressTests: XCTestCase {
    private var root: URL!
    private let fm = FileManager.default

    override func setUpWithError() throws {
        root = fm.temporaryDirectory.appendingPathComponent("ArborProgress-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? fm.removeItem(at: root)
    }

    private func url(_ path: String) -> URL { root.appendingPathComponent(path) }
    private func write(_ path: String, bytes: Int) throws {
        try fm.createDirectory(at: url(path).deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(repeating: 7, count: bytes).write(to: url(path))
    }
    private func read(_ path: String) -> String? { try? String(contentsOf: url(path), encoding: .utf8) }

    // MARK: Copy engine

    func testFolderCopyReportsItemsAndBytesAndKeepsLinksAndAttributes() throws {
        try write("src/a.bin", bytes: 300_000)
        try write("src/sub/b.bin", bytes: 1_000)
        try fm.createSymbolicLink(atPath: url("src/sub/link").path, withDestinationPath: "../a.bin")
        XCTAssertEqual(setxattr(url("src/sub/b.bin").path, "com.example.arbor", "yes", 3, 0, 0), 0)

        let progress = OperationProgress(total: 1)
        let ops: [FileOp] = [.copy(url("src"), url("dst"))]
        let sizes = OperationProgress.measure(ops) { false }
        XCTAssertEqual(sizes[0].items, 3)
        XCTAssertEqual(sizes[0].bytes, 301_000 + Int64((try? url("src/sub/link").resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0))
        progress.setTotals(items: sizes[0].items, bytes: sizes[0].bytes)

        _ = try FileOpEngine(fileManager: fm, progress: progress).apply(ops[0])
        let snapshot = progress.snapshot
        XCTAssertEqual(snapshot.itemsDone, 3)
        XCTAssertGreaterThanOrEqual(snapshot.bytesDone, 301_000)
        XCTAssertEqual(try fm.destinationOfSymbolicLink(atPath: url("dst/sub/link").path), "../a.bin")
        var value = [UInt8](repeating: 0, count: 8)
        XCTAssertEqual(getxattr(url("dst/sub/b.bin").path, "com.example.arbor", &value, 8, 0, 0), 3)
        XCTAssertEqual((try? Data(contentsOf: url("dst/a.bin")))?.count, 300_000)
    }

    func testCancellingACopyRemovesWhatItWroteAndKeepsTheSource() throws {
        try write("src/a.bin", bytes: 2_000_000)
        try write("src/b.bin", bytes: 2_000_000)
        let progress = OperationProgress(total: 1)
        progress.cancel()
        XCTAssertThrowsError(try FileOpEngine(fileManager: fm, progress: progress).apply(.copy(url("src"), url("dst")))) { error in
            XCTAssertEqual((error as? CocoaError)?.code, .userCancelled)
        }
        XCTAssertFalse(fm.fileExists(atPath: url("dst").path))
        XCTAssertEqual((try? Data(contentsOf: url("src/a.bin")))?.count, 2_000_000)
    }

    func testPauseHoldsTheCopyUntilResumed() throws {
        try write("big.bin", bytes: 4_000_000)
        let progress = OperationProgress(total: 1)
        progress.pause()
        let done = expectation(description: "copy finished")
        DispatchQueue.global().async {
            _ = try? FileOpEngine(fileManager: FileManager(), progress: progress).apply(.copy(self.url("big.bin"), self.url("copy.bin")))
            done.fulfill()
        }
        Thread.sleep(forTimeInterval: 0.5)
        XCTAssertEqual(progress.snapshot.bytesDone, 0, "nothing is copied while paused")
        progress.resume()
        wait(for: [done], timeout: 10)
        XCTAssertEqual((try? Data(contentsOf: url("copy.bin")))?.count, 4_000_000)
    }

    func testCopyAndMoveNeverOverwriteOrMergeIntoAnExistingItem() throws {
        try write("a/file.txt", bytes: 10)
        try write("b/file.txt", bytes: 20)
        let engine = FileOpEngine(fileManager: fm)
        XCTAssertThrowsError(try engine.apply(.move(url("a/file.txt"), url("b/file.txt"))))
        XCTAssertThrowsError(try engine.apply(.copy(url("a/file.txt"), url("b/file.txt"))))
        XCTAssertThrowsError(try engine.apply(.copy(url("a"), url("b"))), "copying a folder must not merge into an existing one")
        XCTAssertEqual((try? Data(contentsOf: url("a/file.txt")))?.count, 10)
        XCTAssertEqual((try? Data(contentsOf: url("b/file.txt")))?.count, 20)
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: url("b").path), ["file.txt"])
    }

    func testTrashDetectionWorksForFilesAndFolders() throws {
        try write("a.txt", bytes: 1)
        XCTAssertTrue(FileOpEngine.volumeHasTrash(url("a.txt")), "a file on the startup disk can go to the Trash")
        XCTAssertTrue(FileOpEngine.volumeHasTrash(root))
    }

    // MARK: Replace or Skip Files

    func testFileClashesAreAskedAboutTogetherAfterFolders() throws {
        try write("src/Photos/one.jpg", bytes: 1)
        try write("src/Photos/Trip/two.jpg", bytes: 1)
        try write("src/three.jpg", bytes: 1)
        try write("dst/Photos/one.jpg", bytes: 2)
        try write("dst/Photos/Trip/two.jpg", bytes: 2)
        try write("dst/three.jpg", bytes: 2)
        var batches: [[String]] = []
        var folderQuestions: [String] = []
        let planner = TransferPlanner(
            resolveFiles: { conflicts in
                batches.append(conflicts.map(\.name))
                return conflicts.map { _ in .keepBoth }
            },
            askAboutFolder: { conflict in folderQuestions.append(conflict.name); return (.merge, false) }
        )
        let ops = try planner.plan(sources: [url("src/Photos"), url("src/three.jpg")], into: url("dst"), move: false).get()
        XCTAssertEqual(folderQuestions, ["Photos"])
        XCTAssertEqual(batches.count, 1, "one question for every file clash")
        XCTAssertEqual(Set(batches[0]), ["one.jpg", "two.jpg", "three.jpg"])
        let targets = ops.compactMap { op -> String? in
            if case let .copy(_, to) = op { return to.lastPathComponent }
            return nil
        }
        XCTAssertEqual(Set(targets), ["one (2).jpg", "two (2).jpg", "three (2).jpg"])
    }

    func testCancellingTheFileQuestionCancelsEverything() throws {
        try write("src/a.txt", bytes: 1)
        try write("src/b.txt", bytes: 1)
        try write("dst/a.txt", bytes: 2)
        let planner = TransferPlanner(resolveFiles: { _ in nil }, askAboutFolder: { _ in (.merge, false) })
        XCTAssertEqual(planner.plan(sources: [url("src/a.txt"), url("src/b.txt")], into: url("dst"), move: true), .failure(.cancelled))
    }

    // MARK: Undo / Redo in the background

    @MainActor
    func testUndoAndRedoOfAMoveRunInTheBackground() async throws {
        try write("from/a.bin", bytes: 1_000)
        try write("from/b.bin", bytes: 1_000)
        try fm.createDirectory(at: url("to"), withIntermediateDirectories: true)
        let service = FileOperationService.shared
        service.undoManager.removeAllActions()

        await withCheckedContinuation { continuation in
            service.run([.move(url("from/a.bin"), url("to/a.bin")), .move(url("from/b.bin"), url("to/b.bin"))],
                        actionName: "Move", progressTitle: "Moving", window: nil) { _, _ in continuation.resume() }
        }
        XCTAssertTrue(fm.fileExists(atPath: url("to/a.bin").path))

        service.undoManager.undo()
        XCTAssertTrue(service.undoManager.canRedo, "Redo is registered straight away")
        try await waitUntil { self.fm.fileExists(atPath: self.url("from/a.bin").path) && self.fm.fileExists(atPath: self.url("from/b.bin").path) }
        XCTAssertFalse(fm.fileExists(atPath: url("to/a.bin").path))

        service.undoManager.redo()
        XCTAssertTrue(service.undoManager.canUndo)
        try await waitUntil { self.fm.fileExists(atPath: self.url("to/a.bin").path) && self.fm.fileExists(atPath: self.url("to/b.bin").path) }
        XCTAssertFalse(fm.fileExists(atPath: url("from/b.bin").path))
        service.undoManager.removeAllActions()
    }

    @MainActor
    private func waitUntil(_ condition: @escaping () -> Bool, timeout: TimeInterval = 10) async throws {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline { return XCTFail("timed out") }
            try await Task.sleep(nanoseconds: 50_000_000)
        }
    }
}
