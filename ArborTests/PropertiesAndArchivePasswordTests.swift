import XCTest
@testable import Arbor

/// Properties applies on OK and keeps special permission bits; Delete asks before removing standard
/// folders; encrypted archive entries ask for a password instead of failing.
final class PropertiesAndArchivePasswordTests: XCTestCase {
    // MARK: Properties

    func testChangingPermissionBoxesKeepsSetuidSetgidAndSticky() {
        // A shared folder with setgid (2775): unticking "Everyone, Read" must give 2771, not 0771.
        XCTAssertEqual(PropertiesDraft.mode(keepingSpecialBitsOf: 0o2775, checked: 0o771), 0o2771)
        XCTAssertEqual(PropertiesDraft.mode(keepingSpecialBitsOf: 0o1777, checked: 0o755), 0o1755)
        XCTAssertEqual(PropertiesDraft.mode(keepingSpecialBitsOf: 0o4755, checked: 0o700), 0o4700)
        // File type bits (as stat reports them) never leak into the new mode.
        XCTAssertEqual(PropertiesDraft.mode(keepingSpecialBitsOf: 0o100644, checked: 0o600), 0o600)
    }

    func testChangesAreWrittenInASafeOrder() {
        var draft = PropertiesDraft()
        XCTAssertTrue(draft.isEmpty)
        XCTAssertEqual(draft.steps(rename: nil), [])

        // Unlocking comes first, so the rename and permissions can be written to a locked item.
        draft.locked = false
        draft.hidden = true
        draft.permissionBits = 0o640
        XCTAssertEqual(draft.steps(rename: "New"), [.setLocked(false), .rename("New"), .setHidden(true), .setPermissions(0o640)])

        // Locking comes last, after everything else is written.
        draft.locked = true
        XCTAssertEqual(draft.steps(rename: nil), [.setHidden(true), .setPermissions(0o640), .setLocked(true)])

        draft.markDone(.setHidden(true))
        draft.markDone(.setPermissions(0o640))
        draft.markDone(.setLocked(true))
        XCTAssertTrue(draft.isEmpty)
    }

    // MARK: Delete

    func testDeleteUnpinsQuickAccessAndAsksForStandardFolders() {
        let documents = FileManager.default.realHomeDirectory.appendingPathComponent("Documents")
        let project = URL(fileURLWithPath: "/tmp/Project")
        // Delete on a pinned entry in the navigation pane only unpins it.
        XCTAssertEqual(DeletePlan.decide(urls: [project], treeNodeKind: .pinned, isProtected: DragDrop.isProtected), .unpin(project))
        // Documents in the tree (or the file list) asks first.
        XCTAssertEqual(DeletePlan.decide(urls: [documents], treeNodeKind: .folder, isProtected: DragDrop.isProtected), .confirm([documents]))
        XCTAssertEqual(DeletePlan.decide(urls: [project, documents], treeNodeKind: nil, isProtected: DragDrop.isProtected), .confirm([documents]))
        // Ordinary folders go straight to the Trash, as before.
        XCTAssertEqual(DeletePlan.decide(urls: [project], treeNodeKind: .folder, isProtected: DragDrop.isProtected), .proceed)
        XCTAssertEqual(DeletePlan.decide(urls: [project], treeNodeKind: nil, isProtected: DragDrop.isProtected), .proceed)
        XCTAssertTrue(DragDrop.isProtected(FileManager.default.realHomeDirectory.appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs")))
    }

    // MARK: Archive passwords

    func testToolFailuresThatMeanAPasswordIsNeeded() {
        // unzip without a password, and with a wrong one (exit 82, nothing printed with -qq).
        XCTAssertEqual(ArchiveService.passwordProblem(status: 5, message: "skipping: a.txt   unable to get password", hadPassword: false)?.isWrongPassword, false)
        XCTAssertEqual(ArchiveService.passwordProblem(status: 82, message: "", hadPassword: true)?.isWrongPassword, true)
        // 7-Zip.
        XCTAssertEqual(ArchiveService.passwordProblem(status: 2, message: "ERROR: Wrong password : a.txt", hadPassword: false)?.isWrongPassword, false)
        XCTAssertEqual(ArchiveService.passwordProblem(status: 2, message: "Can not open encrypted archive. Wrong password?", hadPassword: true)?.isWrongPassword, true)
        // Other failures are reported as they are.
        XCTAssertNil(ArchiveService.passwordProblem(status: 9, message: "End-of-central-directory signature not found", hadPassword: false))
    }

    func testEncryptedZipEntryOpensOnceThePasswordIsGiven() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent("ArborPassword-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        defer {
            try? fm.removeItem(at: root)
            ArchivePasswords.forgetAll()
        }
        try "secret".write(to: root.appendingPathComponent("a.txt"), atomically: true, encoding: .utf8)
        let archive = root.appendingPathComponent("locked.zip")
        let zip = Process()
        zip.executableURL = URL(fileURLWithPath: "/usr/bin/zip")
        zip.currentDirectoryURL = root
        zip.arguments = ["-q", "-P", "right", archive.path, "a.txt"]
        try zip.run()
        zip.waitUntilExit()
        XCTAssertEqual(zip.terminationStatus, 0)

        func open() throws -> String {
            try String(contentsOf: ArchiveService.extractSingleEntry(archive: archive, innerPath: "a.txt"), encoding: .utf8)
        }
        XCTAssertThrowsError(try open()) { XCTAssertEqual(($0 as? ArchiveError)?.isWrongPassword, false, "\($0)") }
        ArchivePasswords.remember("wrong", for: archive)
        XCTAssertThrowsError(try open()) { XCTAssertEqual(($0 as? ArchiveError)?.isWrongPassword, true, "\($0)") }
        ArchivePasswords.remember("right", for: archive)
        XCTAssertEqual(try open(), "secret")
    }
}

private extension ArchiveError {
    var isWrongPassword: Bool? {
        if case .passwordRequired(let wrong) = self { return wrong }
        return nil
    }
}
