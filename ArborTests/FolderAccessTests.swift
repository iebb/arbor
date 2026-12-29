import AppKit
import XCTest
@testable import Arbor

/// The App Store edition asks for a folder only when it's needed, and never for the whole disk
/// (App Review rejected 1.0.0 for that).
final class FolderAccessTests: XCTestCase {
    private func folder(_ path: String) -> URL { URL(fileURLWithPath: path, isDirectory: true) }

    func testTheStartupDiskIsNeverRequested() {
        XCTAssertFalse(SandboxAccess.mayRequest(folder("/"), granted: []))
        XCTAssertFalse(SandboxAccess.mayRequest(folder("/Users/.."), granted: []))
        XCTAssertTrue(SandboxAccess.mayRequest(folder("/Users/me/Documents"), granted: [], home: folder("/Users/me")))
        // /Volumes lists the startup disk too, as a link to "/".
        let volumes = (try? FileManager.default.contentsOfDirectory(at: folder("/Volumes"), includingPropertiesForKeys: nil)) ?? []
        for link in volumes where link.resolvingSymlinksInPath().path == "/" {
            XCTAssertFalse(SandboxAccess.mayRequest(link, granted: []))
        }
    }

    func testAccessIsRequestedOnlyWhereItHelps() {
        let home = folder("/Users/me")
        for path in ["/Users/me", "/Users/me/Desktop", "/Users/Shared", "/Volumes/USB", "/Volumes/USB/Photos"] {
            XCTAssertTrue(SandboxAccess.mayRequest(folder(path), granted: [], home: home), path)
        }
        for path in ["/", "/Library", "/System", "/usr", "/private/var"] {
            XCTAssertFalse(SandboxAccess.mayRequest(folder(path), toWrite: true, granted: [], home: home), "macOS refuses changes in \(path) anyway")
        }
        XCTAssertEqual(SandboxAccess.mayRequest(folder("/Applications"), toWrite: true, granted: [], home: home),
                       access("/Applications", W_OK) == 0, "administrators may add to Applications, others may not")
        XCTAssertTrue(SandboxAccess.mayRequest(folder("/usr"), granted: [], home: home), "opened by the user, and readable")
        XCTAssertFalse(SandboxAccess.mayRequest(folder("/private/var/db/sudo"), granted: [], home: home), "closed to users")
        XCTAssertFalse(SandboxAccess.mayRequest(folder("/no such folder"), granted: [], home: home))
    }

    /// macOS opens the panel at the home folder when asked for the Trash, so asking would only add access
    /// to the home folder and leave the Trash closed.
    func testTheTrashIsNeverRequested() {
        let home = folder("/Users/me")
        for path in ["/Users/me/.Trash", "/Users/me/.Trash/Old", "/Volumes/USB/.Trashes", "/Volumes/USB/.Trashes/501"] {
            XCTAssertFalse(SandboxAccess.mayRequest(folder(path), granted: [], home: home), path)
            XCTAssertFalse(SandboxAccess.mayRequest(folder(path), toWrite: true, granted: [], home: home), path)
        }
        XCTAssertFalse(SandboxAccess.mayRequest(FileManager.default.userTrashURL, granted: []))
        XCTAssertTrue(SandboxAccess.mayRequest(folder("/Users/me/Trash"), granted: [], home: home), "an ordinary folder")
    }

    func testAnotherFolderThanTheOneAskedForIsNoticed() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("arbor-chosen-\(UUID().uuidString)", isDirectory: true)
        let wanted = root.appendingPathComponent("Wanted", isDirectory: true), link = root.appendingPathComponent("Link")
        try FileManager.default.createDirectory(at: wanted, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: wanted)
        defer { try? FileManager.default.removeItem(at: root) }
        XCTAssertFalse(SandboxAccess.isDifferent(wanted, from: wanted))
        XCTAssertFalse(SandboxAccess.isDifferent(URL(fileURLWithPath: wanted.path + "/"), from: wanted))
        XCTAssertFalse(SandboxAccess.isDifferent(link.resolvingSymlinksInPath(), from: wanted))
        XCTAssertTrue(SandboxAccess.isDifferent(root, from: wanted), "the folder around it gives away more than was asked for")
        XCTAssertFalse(SandboxAccess.isDifferent(root, from: nil), "any folder was asked for")
    }

    /// A folder Arbor can't list must not pass for an empty one.
    @MainActor
    func testAnUnreadableFolderIsNotEmpty() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("arbor-closed-\(UUID().uuidString)", isDirectory: true)
        let closed = root.appendingPathComponent("Closed", isDirectory: true)
        try FileManager.default.createDirectory(at: closed.appendingPathComponent("Inside"), withIntermediateDirectories: true)
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: closed.path)
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: closed.path)
            try? FileManager.default.removeItem(at: root)
        }
        XCTAssertTrue(DirectoryLoader.isUnreadable(closed))
        XCTAssertFalse(DirectoryLoader.isUnreadable(root))
        XCTAssertFalse(DirectoryLoader.isUnreadable(root.appendingPathComponent("gone")))
        let inClosed = await DirectoryLoader.subfolders(of: closed, showHidden: false)
        XCTAssertNil(inClosed)
        let inRoot = await DirectoryLoader.subfolders(of: root, showHidden: false)
        XCTAssertEqual(inRoot?.map(\.name), ["Closed"])

        let node = TreeNode(kind: .folder, url: closed, title: "Closed")
        node.children = []
        XCTAssertFalse(node.isExpandable)
        node.isUnreadable = true
        XCTAssertTrue(node.isExpandable, "it keeps its arrow")

        let item = try XCTUnwrap(FileItem(url: closed))
        let tip = ItemToolTip.text(for: item, includeFolderSize: true)
        XCTAssertFalse(tip.contains(String(localized: "Empty folder")), tip)
        XCTAssertTrue(tip.contains(String(localized: "Arbor isn't allowed to read this folder")), tip)
    }

    func testOrdinaryPermissionsDecideForSystemFolders() {
        func allows(_ mode: mode_t, toWrite: Bool, user: uid_t = 501, groups: [gid_t] = [20]) -> Bool {
            SandboxAccess.allows(mode: mode, owner: 0, group: 80, toWrite: toWrite, user: user, groups: groups)
        }
        // /Applications belongs to root and the admin group (80).
        XCTAssertTrue(allows(0o775, toWrite: true, groups: [20, 80]))
        XCTAssertFalse(allows(0o775, toWrite: true), "a standard user can't add to /Applications")
        XCTAssertTrue(allows(0o775, toWrite: false))
        XCTAssertFalse(allows(0o755, toWrite: true, groups: [20, 80]))
        XCTAssertFalse(allows(0o700, toWrite: false, groups: [20, 80]))
        XCTAssertFalse(allows(0o705, toWrite: false, groups: [80]), "the group's own bits count, not everyone's")
        XCTAssertTrue(allows(0o700, toWrite: true, user: 0))
    }

    func testAFolderAlreadyChosenIsNotRequestedAgain() {
        let documents = folder("/Users/me/Documents")
        XCTAssertFalse(SandboxAccess.mayRequest(documents, granted: [URL(fileURLWithPath: "/Users/me/Documents")], home: folder("/Users/me")))
        XCTAssertTrue(SandboxAccess.mayRequest(documents, granted: [folder("/Users/me")], home: folder("/Users/me")),
                      "macOS may protect a folder inside an allowed one; choosing it by itself helps")
    }

    func testAnAllowedFolderCoversWhatIsInside() {
        let granted = [folder("/Users/me/Documents")]
        XCTAssertTrue(SandboxAccess.isCovered(folder("/Users/me/Documents"), by: granted))
        XCTAssertTrue(SandboxAccess.isCovered(folder("/Users/me/Documents/Work/2026"), by: granted))
        XCTAssertFalse(SandboxAccess.isCovered(folder("/Users/me/Documents 2"), by: granted))
        XCTAssertFalse(SandboxAccess.isCovered(folder("/Users/me"), by: granted))
        XCTAssertTrue(SandboxAccess.isCovered(folder("/Users/me"), by: [folder("/")]), "a disk allowed in an earlier version still counts")
        XCTAssertFalse(SandboxAccess.isCovered(folder("/Users/me"), by: []))
    }

    func testOnlyTheFoldersAnOperationTouchesAreAskedFor() {
        let from = URL(fileURLWithPath: "/a/one.txt"), to = URL(fileURLWithPath: "/b/one.txt")
        func paths(_ op: FileOp) -> [String] { SandboxAccess.foldersChanged(by: [op]).map(\.folder.path) }
        XCTAssertEqual(paths(.copy(from, to)), ["/b"], "reading the original needs no permission to change its folder")
        XCTAssertEqual(paths(.move(from, to)), ["/a", "/b"])
        XCTAssertEqual(paths(.trash(from)), ["/a"])
        XCTAssertEqual(paths(.createFolder(to)), ["/b"])
        XCTAssertEqual(paths(.rotate(from, degrees: 90)), ["/a"])
        // Access to a dragged-in item is enough to take it away, but not to add something next to it.
        let move = SandboxAccess.foldersChanged(by: [.move(from, to)])
        XCTAssertEqual(move.map(\.item), [from, nil])
        XCTAssertNil(SandboxAccess.foldersChanged(by: [.rotate(from, degrees: 90)]).first?.item)
    }

    func testAMissingFolderLeadsToTheOneAboveIt() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("arbor-access-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        XCTAssertTrue(SandboxAccess.nearestExisting(root.appendingPathComponent("gone/deeper")).isSameItem(as: root))
        XCTAssertTrue(SandboxAccess.nearestExisting(root).isSameItem(as: root))
    }

    func testTheDownloadEditionNeverAsks() {
        XCTAssertFalse(SandboxAccess.isBlocked(folder("/private/var/db")))
        XCTAssertFalse(SandboxAccess.isWriteBlocked(folder("/Library")))
        XCTAssertTrue(SandboxAccess.ensureAccess(toChange: folder("/Library")))
        XCTAssertTrue(SandboxAccess.ensureAccess(for: [.trash(URL(fileURLWithPath: "/Library/x"))]))
    }

    func testWindowsOpenAtThisMacUntilHomeCanBeRead() {
        XCTAssertEqual(StartLocation.home.location { _ in true }, .thisMac)
        XCTAssertEqual(StartLocation.home.location { _ in false }, .home)
        XCTAssertEqual(StartLocation.documents.location { _ in true }, StartLocation.documents.location, "a chosen folder opens as chosen")
        XCTAssertEqual(StartLocation.thisMac.location { _ in true }, .thisMac)
    }

    @MainActor
    func testAMessageCanHaveAButton() throws {
        let host = ContentHostViewController()
        let button = try XCTUnwrap(host.view.subviews.compactMap { $0 as? ClosureButton }.first)
        XCTAssertTrue(button.isHidden)
        var presses = 0
        host.setMessage("Needs permission", button: ("Grant Access…", { presses += 1 }))
        XCTAssertFalse(button.isHidden)
        host.view.layoutSubtreeIfNeeded()
        button.performClick(nil)
        XCTAssertEqual(presses, 1)
        host.setMessage("This folder is empty.")
        XCTAssertTrue(button.isHidden, "a later message must not keep the old button")
        host.setMessage(nil)
        XCTAssertTrue(button.isHidden)
        XCTAssertNil(host.message)
    }

    /// No text may send people to the startup disk again, in any language.
    func testNoTextSuggestsTheWholeDisk() throws {
        let tables = try XCTUnwrap(Bundle.main.urls(forResourcesWithExtension: "strings", subdirectory: nil, localization: "ja"))
        XCTAssertFalse(tables.isEmpty)
        for language in Bundle.main.localizations {
            for table in Bundle.main.urls(forResourcesWithExtension: "strings", subdirectory: nil, localization: language) ?? [] {
                for (key, value) in NSDictionary(contentsOf: table) as? [String: String] ?? [:] {
                    XCTAssertFalse((key + value).contains("Macintosh HD"), "\(language): \(key)")
                }
            }
        }
    }
}
