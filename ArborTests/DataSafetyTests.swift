import XCTest
@testable import Arbor

/// Regression tests for operations that could lose or overwrite user data.
final class DataSafetyTests: XCTestCase {
    private var root: URL!
    private let fm = FileManager.default

    override func setUpWithError() throws {
        root = fm.temporaryDirectory.appendingPathComponent("ArborSafety-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? fm.removeItem(at: root)
    }

    private func url(_ path: String) -> URL { root.appendingPathComponent(path) }
    private func write(_ path: String, _ text: String) throws {
        try fm.createDirectory(at: url(path).deletingLastPathComponent(), withIntermediateDirectories: true)
        try text.write(to: url(path), atomically: true, encoding: .utf8)
    }
    private func read(_ path: String) -> String? { try? String(contentsOf: url(path), encoding: .utf8) }

    private func requireCaseInsensitiveVolume() throws {
        let caseSensitive = (try? root.resourceValues(forKeys: [.volumeSupportsCaseSensitiveNamesKey]))?.volumeSupportsCaseSensitiveNames ?? true
        if caseSensitive { throw XCTSkip("Needs a case-insensitive volume") }
    }

    private func planner(file: TransferPlanner.FileChoice = .replace, folder: TransferPlanner.FolderChoice = .merge) -> TransferPlanner {
        TransferPlanner(resolveFiles: { $0.map { _ in file } }, askAboutFolder: { _ in (folder, false) })
    }

    // MARK: Same file through a differently cased path

    func testPastingIntoTheSameFolderUnderAnotherCaseNeverTrashesTheSource() throws {
        try requireCaseInsensitiveVolume()
        try write("Docs/report.txt", "only copy")
        let ops = try planner(file: .replace).plan(sources: [url("Docs/report.txt")], into: url("docs"), move: false).get()
        XCTAssertFalse(ops.contains { if case .trash = $0 { return true }; return false }, "Replace must not be offered for the source itself")
        XCTAssertEqual(ops.count, 1)
        guard case .copy(_, let to) = ops[0] else { return XCTFail("expected a copy") }
        XCTAssertEqual(to.lastPathComponent, "report - Copy.txt")

        let moves = try planner(file: .replace).plan(sources: [url("Docs/report.txt")], into: url("docs"), move: true).get()
        XCTAssertTrue(moves.isEmpty, "moving an item onto itself does nothing")
    }

    func testMovingAFolderIntoItselfUnderAnotherCaseIsRefused() throws {
        try requireCaseInsensitiveVolume()
        try write("Docs/sub/a.txt", "a")
        let result = planner().plan(sources: [url("Docs")], into: url("docs/sub"), move: true)
        XCTAssertEqual(result, .failure(.intoItself(name: "Docs")))
    }

    func testDestinationNamesRestoreTheOriginalName() throws {
        try write("Trash/report 10.32.15.docx", "x")
        try fm.createDirectory(at: url("Work"), withIntermediateDirectories: true)
        var planner = planner()
        planner.destinationNames = [url("Trash/report 10.32.15.docx").pathKey: "report.docx"]
        let ops = try planner.plan(sources: [url("Trash/report 10.32.15.docx")], into: url("Work"), move: true).get()
        guard case .move(_, let to)? = ops.first else { return XCTFail("expected a move") }
        XCTAssertEqual(to.lastPathComponent, "report.docx")
    }

    // MARK: Batch rename

    func testBatchRenameDropsRenamesWhoseNameStaysTaken() throws {
        // \"Holiday (2).jpg\" isn't part of the rename, so \"Holiday (1).jpg\" can't take that name, and
        // then \"x.jpg\" can't take \"Holiday (1).jpg\" either. Nothing may be left half-renamed.
        try write("x.jpg", "x")
        try write("Holiday (1).jpg", "1")
        try write("Holiday (2).jpg", "2")
        let pairs = FileOperationService.plannableRenames([
            (url("x.jpg"), url("Holiday (1).jpg")),
            (url("Holiday (1).jpg"), url("Holiday (2).jpg")),
        ])
        XCTAssertTrue(pairs.isEmpty)
    }

    func testBatchRenameAllowsSwappingNames() throws {
        try write("a.txt", "a")
        try write("b.txt", "b")
        let pairs = FileOperationService.plannableRenames([(url("a.txt"), url("b.txt")), (url("b.txt"), url("a.txt"))])
        XCTAssertEqual(pairs.count, 2)
    }

    // MARK: Tags

    func testEditingTagsOnSeveralItemsKeepsTagsOnlySomeOfThemHave() {
        let work = FinderTag(name: "Work")
        let red = FinderTag(name: "Red")
        let travel = FinderTag(name: "Travel")
        let a = [work, red]
        let b = [work, travel]
        let common = FinderTags.commonTags([a, b])
        XCTAssertEqual(common.map(\.name), ["Work"])

        // The dialog showed \"Work\"; the user replaced it with \"Finance\".
        let edited = [FinderTag(name: "Finance")]
        XCTAssertEqual(FinderTags.updatedTags(current: a, common: common, edited: edited).map(\.name), ["Red", "Finance"])
        XCTAssertEqual(FinderTags.updatedTags(current: b, common: common, edited: edited).map(\.name), ["Travel", "Finance"])
        // Leaving the field unchanged changes nothing.
        XCTAssertEqual(FinderTags.updatedTags(current: a, common: common, edited: common).map(\.name), ["Work", "Red"])
    }

    // MARK: Archives

    func testArchiveArgumentsCantBeReadAsOptions() {
        XCTAssertEqual(ArchiveService.fileArguments(["-m", "a.txt", "--x"]), ["./-m", "a.txt", "./--x"])
        XCTAssertEqual(ArchiveService.unzipPattern("-d/x*[1]?.txt"), "[-]d/x[*][[]1][?].txt")
    }

    func testCompressingNeverDeletesAnExistingFileOrTheSource() throws {
        try write("Photos/a.txt", "photo")
        try write("Photos.zip", "an older archive")
        var options = ArchiveCompressionOptions(archiveName: "Photos.zip", destinationFolder: root, format: .zip)
        XCTAssertThrowsError(try ArchiveService.compress([url("Photos")], options: options))
        XCTAssertEqual(read("Photos.zip"), "an older archive")

        // A name without an extension points at the source folder itself.
        options.archiveName = "Photos"
        XCTAssertThrowsError(try ArchiveService.compress([url("Photos")], options: options))
        XCTAssertEqual(read("Photos/a.txt"), "photo")
    }

    func testZippingAFileNamedLikeAnOptionKeepsTheOriginals() throws {
        try write("-m", "dash")
        try write("b.txt", "b")
        let options = ArchiveCompressionOptions(archiveName: "out.zip", destinationFolder: root, format: .zip, level: .maximum, method: .deflate, excludeMacMetadata: true)
        let archive = try ArchiveService.compress([url("-m"), url("b.txt")], options: options)
        XCTAssertEqual(read("-m"), "dash", "zip's -m would have deleted the originals")
        XCTAssertEqual(read("b.txt"), "b")
        let staging = try ArchiveService.extractToStaging(archive, in: root)
        XCTAssertEqual(try String(contentsOf: staging.appendingPathComponent("-m"), encoding: .utf8), "dash")
    }

    func testExtractingNeverOverwritesExistingFiles() throws {
        try write("pack/report.txt", "from the archive")
        let options = ArchiveCompressionOptions(archiveName: "pack.zip", destinationFolder: root, format: .zip, level: .maximum, method: .deflate, excludeMacMetadata: true)
        let archive = try ArchiveService.compress([url("pack/report.txt")], options: options)
        try write("report.txt", "my edited copy")

        let staging = try ArchiveService.extractToStaging(archive, in: root)
        XCTAssertEqual(read("report.txt"), "my edited copy")
        XCTAssertTrue(staging.lastPathComponent.hasPrefix(ArchiveService.stagingPrefix))
        XCTAssertEqual(try String(contentsOf: staging.appendingPathComponent("report.txt"), encoding: .utf8), "from the archive")

        let entry = try ArchiveService.extractEntryToStaging(archive: archive, innerPath: "report.txt", in: root)
        XCTAssertEqual(read("report.txt"), "my edited copy")
        XCTAssertEqual(try String(contentsOf: entry.item, encoding: .utf8), "from the archive")
    }

    func testFailedExtractionLeavesNoFolderBehind() throws {
        try write("broken.zip", "not really a zip")
        XCTAssertThrowsError(try ArchiveService.extractToNewFolder(url("broken.zip"), in: root))
        let leftovers = try fm.contentsOfDirectory(atPath: root.path).filter { $0 != "broken.zip" }
        XCTAssertEqual(leftovers, [])
    }
}
