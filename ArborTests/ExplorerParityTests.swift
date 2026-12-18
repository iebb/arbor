import XCTest
import ImageIO
import UniformTypeIdentifiers
@testable import Arbor

/// Explorer keys, lossless Rotate, drag safety and dragging folders out of archives.
final class ExplorerParityTests: XCTestCase {
    private var root: URL!
    private let fm = FileManager.default

    override func setUpWithError() throws {
        root = fm.temporaryDirectory.appendingPathComponent("ArborParity-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws { try? fm.removeItem(at: root) }

    // MARK: Home / End / Page Up / Page Down

    func testPageAndEdgeMovesSelectLikeExplorer() {
        let down = SelectionMove.pageDown(page: 10).apply(count: 100, selected: [5], anchor: nil, extend: false)
        XCTAssertEqual(down?.selection, 14...14)
        XCTAssertEqual(SelectionMove.pageDown(page: 10).apply(count: 100, selected: [95], anchor: nil, extend: false)?.focus, 99)
        XCTAssertEqual(SelectionMove.pageUp(page: 10).apply(count: 100, selected: [5], anchor: nil, extend: false)?.focus, 0)
        XCTAssertEqual(SelectionMove.pageDown(page: 10).apply(count: 100, selected: [], anchor: nil, extend: false)?.focus, 8)
        XCTAssertEqual(SelectionMove.last.apply(count: 3, selected: [0], anchor: nil, extend: false)?.selection, 2...2)
        XCTAssertNil(SelectionMove.first.apply(count: 0, selected: [], anchor: nil, extend: false))
    }

    func testShiftMovesExtendFromTheAnchor() {
        let end = SelectionMove.last.apply(count: 50, selected: [10], anchor: nil, extend: true)
        XCTAssertEqual(end?.selection, 10...49)
        XCTAssertEqual(end?.anchor, 10)
        // Shift+Home next keeps the same anchor and flips the range.
        let home = SelectionMove.first.apply(count: 50, selected: Array(10...49), anchor: end?.anchor, extend: true)
        XCTAssertEqual(home?.selection, 0...10)
    }

    // MARK: Rotate

    func testOrientationTagTurnsAndComesBackAfterFourTurns() {
        XCTAssertEqual(ImageRotator.orientation(1, turnedClockwise: 1), 6)
        XCTAssertEqual(ImageRotator.orientation(1, turnedClockwise: 3), 8)
        XCTAssertEqual(ImageRotator.orientation(2, turnedClockwise: 1), 7)
        for value in 1...8 {
            XCTAssertEqual(ImageRotator.orientation(value, turnedClockwise: 4), value)
            XCTAssertEqual(ImageRotator.orientation(ImageRotator.orientation(value, turnedClockwise: 1), turnedClockwise: 3), value)
        }
    }

    func testRotatingAJPEGChangesOnlyItsOrientationAndUndoesCleanly() throws {
        let url = root.appendingPathComponent("photo.jpg")
        try writeJPEG(to: url)
        let pixelsBefore = try decodedPixels(url)

        let change = try FileOpEngine(fileManager: fm).apply(.rotate(url, degrees: 90))
        XCTAssertEqual(orientation(of: url), 6)
        XCTAssertEqual(try decodedPixels(url), pixelsBefore, "the picture data isn't re-compressed")

        guard let inverse = change?.inverse else { return XCTFail("rotation can be undone") }
        _ = try FileOpEngine(fileManager: fm).apply(inverse)
        XCTAssertEqual(orientation(of: url), 1)
        XCTAssertEqual(try fm.contentsOfDirectory(atPath: root.path), ["photo.jpg"], "no temporary files are left")
    }

    // MARK: Drag and drop

    func testHomeTrashDrivesAndStandardFoldersAreProtectedFromDragMoves() {
        let home = fm.realHomeDirectory
        XCTAssertTrue(DragDrop.isProtected(home))
        XCTAssertTrue(DragDrop.isProtected(home.appendingPathComponent("Documents", isDirectory: true)))
        XCTAssertTrue(DragDrop.isProtected(fm.userTrashURL))
        XCTAssertTrue(DragDrop.isProtected(URL(fileURLWithPath: "/")))
        XCTAssertFalse(DragDrop.isProtected(home.appendingPathComponent("Documents/Report", isDirectory: true)))
        XCTAssertFalse(DragDrop.isProtected(root))
    }

    func testAFolderInsideAnArchiveIsExtractedWithEverythingInIt() throws {
        let source = root.appendingPathComponent("src/Pack/Sub", isDirectory: true)
        try fm.createDirectory(at: source, withIntermediateDirectories: true)
        try Data("a".utf8).write(to: source.appendingPathComponent("a.txt"))
        try Data("b".utf8).write(to: source.deletingLastPathComponent().appendingPathComponent("b.txt"))
        for format in [ArchiveFormat.zip, .tarGz] {
            let archive = try ArchiveService.compress([root.appendingPathComponent("src/Pack")], format: format, into: root)
            let out = root.appendingPathComponent("out-\(format.rawValue)", isDirectory: true)
            try fm.createDirectory(at: out, withIntermediateDirectories: true)
            let staged = try ArchiveService.extractEntryToStaging(archive: archive, innerPath: "Pack/Sub", in: out)
            XCTAssertEqual(try String(contentsOf: staged.item.appendingPathComponent("a.txt"), encoding: .utf8), "a", format.rawValue)
        }
    }

    // MARK: Helpers

    private func writeJPEG(to url: URL) throws {
        let width = 8, height = 4
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        for i in 0..<(width * height) { bytes[i * 4] = UInt8(i * 7 % 255); bytes[i * 4 + 3] = 255 }
        let context = CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let image = context.makeImage()!
        let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
    }

    private func orientation(of url: URL) -> Int? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        return properties?[kCGImagePropertyOrientation] as? Int ?? 1
    }

    /// The decoded pixels, ignoring orientation, so re-compression would show up as a difference.
    private func decodedPixels(_ url: URL) throws -> Data {
        let source = try XCTUnwrap(CGImageSourceCreateWithURL(url as CFURL, nil))
        let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(source, 0, nil))
        return try XCTUnwrap(image.dataProvider?.data as Data?)
    }
}
