import XCTest
@testable import Arbor

/// The faster paths behind selection, loading and search must give the same answers as before.
final class PerformanceTests: XCTestCase {
    private var root: URL!
    private let fm = FileManager.default

    override func setUpWithError() throws {
        root = fm.temporaryDirectory.appendingPathComponent("ArborPerf-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws { try? fm.removeItem(at: root) }

    private func item(_ name: String, folder: Bool = false) -> FileItem {
        FileItem(url: URL(fileURLWithPath: "/tmp/\(name)"), name: name, isDirectory: folder, isPackage: false,
                 isSymbolicLink: false, isAlias: false, isHidden: false, size: nil, modified: nil, created: nil,
                 kind: folder ? "File folder" : "File", contentType: nil, linkedFolderURL: nil)
    }

    func testMergingSortedBatchesMatchesSortingEverything() {
        let names = (0..<300).map { "file\(($0 * 7919) % 1000).txt" } + ["Zeta", "alpha", "Mid"]
        let all = names.enumerated().map { item($0.element, folder: $0.offset % 50 == 0) }
        for order in [SortOrder(key: .name, ascending: true), SortOrder(key: .name, ascending: false)] {
            var merged: [FileItem] = []
            for chunk in stride(from: 0, to: all.count, by: 37) {
                let batch = Array(all[chunk..<min(chunk + 37, all.count)]).sorted(by: order)
                merged = merged.merged(with: batch, by: order)
            }
            XCTAssertEqual(merged.map(\.name), all.sorted(by: order).map(\.name))
        }
    }

    func testPathChecksNeedNoDiskAccess() {
        XCTAssertTrue(URL(fileURLWithPath: "/").isVolumeRoot)
        XCTAssertFalse(URL(fileURLWithPath: "/Users").isVolumeRoot)
        XCTAssertTrue(FileManager.default.userTrashURL.isTrashFolder)
        XCTAssertTrue(FileManager.default.userTrashURL.appendingPathComponent("x/..").isTrashFolder, "dot segments are resolved")
        XCTAssertFalse(root.isTrashFolder)
        XCTAssertEqual(URL(fileURLWithPath: "/a/b/../c/").lexicalPathKey, "/a/c")
    }

    func testTreeListingSkipsFilesButKeepsFoldersAndFolderLinks() throws {
        try fm.createDirectory(at: root.appendingPathComponent("B"), withIntermediateDirectories: true)
        try fm.createDirectory(at: root.appendingPathComponent("a"), withIntermediateDirectories: true)
        for i in 0..<50 { try Data().write(to: root.appendingPathComponent("f\(i).txt")) }
        try fm.createSymbolicLink(at: root.appendingPathComponent("link"), withDestinationURL: root.appendingPathComponent("B"))
        let names = DirectoryLoader.subfoldersNow(of: root, showHidden: false, hideProtected: true).map(\.name)
        XCTAssertEqual(names, ["a", "B", "link"])
    }

    func testUntaggedFilesReadNoTagsAndTaggedFilesStillDo() throws {
        let plain = root.appendingPathComponent("plain.txt")
        let tagged = root.appendingPathComponent("tagged.txt")
        try Data().write(to: plain)
        try Data().write(to: tagged)
        try FinderTags.setTags([FinderTag(name: "Work")], for: tagged)
        XCTAssertEqual(FinderTags.tags(for: plain).count, 0)
        XCTAssertEqual(FinderTags.tags(for: tagged).map(\.name), ["Work"])
    }

    func testFolderTipReadsAtMostTheLimit() throws {
        for i in 0..<200 { try Data().write(to: root.appendingPathComponent("f\(i)")) }
        try fm.createDirectory(at: root.appendingPathComponent("sub"), withIntermediateDirectories: true)
        try Data().write(to: root.appendingPathComponent(".hidden"))
        let entries = ItemToolTip.firstEntries(of: root, limit: 64)
        XCTAssertEqual(entries.count, 64)
        XCTAssertFalse(entries.contains { $0.0 == ".hidden" })
        XCTAssertEqual(ItemToolTip.firstEntries(of: root, limit: 1000).filter(\.1).map(\.0), ["sub"])
    }

    func testEmptyTrashCheckIgnoresBookkeepingFiles() throws {
        // The check `TrashService` runs in the background for each Trash folder (`isEmpty` is its cached
        // answer, so it isn't compared with the real Trash here).
        let trash = root.appendingPathComponent("FakeTrash", isDirectory: true)
        try fm.createDirectory(at: trash, withIntermediateDirectories: true)
        try Data().write(to: trash.appendingPathComponent(".DS_Store"))
        try Data().write(to: trash.appendingPathComponent(".localized"))
        XCTAssertTrue(TrashService.isEmptyFolder(trash))
        try Data().write(to: trash.appendingPathComponent("old report.txt"))
        XCTAssertFalse(TrashService.isEmptyFolder(trash))
        // A Trash folder that doesn't exist counts as empty.
        XCTAssertTrue(TrashService.isEmptyFolder(root.appendingPathComponent("missing")))
    }

    // MARK: Opening a big folder

    func testTypesFromTheExtensionMatchWhatMacOSSaysPerFile() throws {
        let names = ["a.txt", "b.JPG", "c.pdf", "d.png", "e.md", "f.swift", "g.docx", "h.zip", "i.html", "j.json",
                     "k.mp4", "l.mov", "m.heic", "n.csv", "o.tar.gz", "noext", "p.unknownext123"]
        for name in names { try Data("x".utf8).write(to: root.appendingPathComponent(name)) }
        for name in names {
            let url = root.appendingPathComponent(name)
            let item = try XCTUnwrap(FileItem(url: url))
            let values = try url.resourceValues(forKeys: [.localizedTypeDescriptionKey, .contentTypeKey])
            XCTAssertEqual(item.kind, values.localizedTypeDescription, name)
            XCTAssertEqual(item.contentType, values.contentType, name)
        }
        let folder = root.appendingPathComponent("sub", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        XCTAssertEqual(FileItem(url: folder)?.contentType, .folder)
    }

    func testListingABigFolderIsQuickAndSkipsTags() async throws {
        let folder = root.appendingPathComponent("big", isDirectory: true)
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        let extensions = ["txt", "jpg", "pdf", "png", "docx", "mp3", "swift", "json"]
        for index in 0..<20_000 {
            fm.createFile(atPath: folder.appendingPathComponent("file \(index).\(extensions[index % extensions.count])").path, contents: nil)
        }
        let tagged = folder.appendingPathComponent("file 7.json")
        try FinderTags.setTags([FinderTag(name: "Red", color: .red)], for: tagged)
        let start = Date()
        let items = try await DirectoryLoader.load(folder, showHidden: false)
        let elapsed = Date().timeIntervalSince(start)
        XCTAssertEqual(items.count, 20_000)
        XCTAssertTrue(items.allSatisfy(\.tags.isEmpty), "tags are read in a second pass")
        // Launch Services per file took over a second for this many; the extension cache doesn't.
        XCTAssertLessThan(elapsed, 1.0, "listed 20,000 files in \(elapsed) s")
        let tags = await DirectoryLoader.tags(of: items)
        XCTAssertEqual(tags.count, 1)
        let listedPath = try XCTUnwrap(items.first { $0.name == tagged.lastPathComponent }).url.path
        XCTAssertEqual(tags[listedPath]?.map(\.name), ["Red"])
    }
}
