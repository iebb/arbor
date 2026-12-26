import AppKit
import UniformTypeIdentifiers
import XCTest
@testable import Arbor

/// Window sizes, the collapsing command bar, archive entry identity, drive properties, text direction
/// and the welcome page.
final class WindowAndWelcomeTests: XCTestCase {
    // MARK: Window size

    private let laptop = NSRect(x: 0, y: 84, width: 1470, height: 860)

    func testRestoredWindowIsFittedToTheScreen() {
        let huge = WindowFrame.fitted(NSRect(x: 0, y: 84, width: 20637, height: 1326), to: [laptop])
        XCTAssertEqual(huge, laptop)
        let normal = NSRect(x: 100, y: 200, width: 1180, height: 700)
        XCTAssertEqual(WindowFrame.fitted(normal, to: [laptop]), normal)
        // Partly off the edge is where the user put it.
        let overhanging = NSRect(x: 900, y: 200, width: 1180, height: 700)
        XCTAssertEqual(WindowFrame.fitted(overhanging, to: [laptop]), overhanging)
    }

    func testWindowFromADisconnectedDisplayComesBack() {
        let external = NSRect(x: 5000, y: 200, width: 1180, height: 700)
        let fitted = WindowFrame.fitted(external, to: [laptop])
        XCTAssertTrue(laptop.contains(fitted))
        XCTAssertEqual(fitted.size, external.size)
        XCTAssertEqual(WindowFrame.fitted(external, to: []), external)
    }

    func testWindowIsFittedToTheScreenItIsOn() {
        let second = NSRect(x: 1470, y: 0, width: 2560, height: 1410)
        let onSecond = NSRect(x: 1600, y: 0, width: 2300, height: 1300)
        XCTAssertEqual(WindowFrame.fitted(onSecond, to: [laptop, second]), onSecond)
    }

    /// The width `view` ends up with when the window wants `width` (at the priority with which a window
    /// keeps its size): larger means the view would push the window wider.
    private func settledWidth(_ view: NSView, wanting width: CGFloat) -> CGFloat {
        let holder = NSView(frame: NSRect(x: 0, y: 0, width: 3000, height: 600))
        view.translatesAutoresizingMaskIntoConstraints = false
        holder.addSubview(view)
        let wanted = view.widthAnchor.constraint(equalToConstant: width)
        wanted.priority = .windowSizeStayPut
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: holder.leadingAnchor), view.topAnchor.constraint(equalTo: holder.topAnchor),
            view.heightAnchor.constraint(equalToConstant: 400), wanted,
        ])
        holder.layoutSubtreeIfNeeded()
        return view.frame.width
    }

    func testLongMessageDoesNotWidenTheWindow() {
        let host = ContentHostViewController()
        _ = host.view
        host.setMessage(String(repeating: "A long message about what went wrong. ", count: 100))
        XCTAssertEqual(settledWidth(host.view, wanting: 500), 500, accuracy: 1)
        let label = host.view.subviews.compactMap { $0 as? NSTextField }.first
        XCTAssertLessThanOrEqual(label?.frame.width ?? .infinity, 441)
        XCTAssertGreaterThan(label?.frame.height ?? 0, 100, "The message should wrap onto several lines")
    }

    func testRightHalfOfDualPaneDoesNotSaveItsNavigationPane() {
        let before = Preferences.shared.showNavigationPane
        defer { Preferences.shared.showNavigationPane = before }
        Preferences.shared.showNavigationPane = true
        let right = BrowserViewController(location: .thisMac, isSecondary: true)
        _ = right.view
        XCTAssertTrue(right.navigationSplitItem.isCollapsed)
        right.setNavigationPaneVisible(false)
        XCTAssertTrue(Preferences.shared.showNavigationPane)
    }

    // MARK: Command bar

    private let titled: [CommandBarItem: CGFloat] = Dictionary(uniqueKeysWithValues: CommandBarItem.allCases.map {
        ($0, CommandBarItem.editing.contains($0) ? 32 : 90)
    })
    private let iconOnly: [CommandBarItem: CGFloat] = Dictionary(uniqueKeysWithValues: CommandBarItem.allCases.map { ($0, 32) })

    private func plan(_ width: CGFloat) -> CommandBarPlan {
        CommandBarPlan.fitting(width, titled: titled, iconOnly: iconOnly, more: 32)
    }

    func testCommandBarDropsNamesBeforeButtons() {
        XCTAssertEqual(plan(1180), CommandBarPlan())
        let narrower = plan(700)
        XCTAssertTrue(narrower.hidden.isEmpty)
        XCTAssertTrue(narrower.untitled.isSuperset(of: CommandBarItem.panes))
        XCTAssertFalse(narrower.untitled.contains(.new))
        let half = plan(360)
        XCTAssertTrue(half.hidden.isSuperset(of: CommandBarItem.panes))
        XCTAssertFalse(half.hidden.contains(.new))
        XCTAssertFalse(half.hidden.contains(.cut))
    }

    func testCommandBarAlwaysFits() {
        for width in stride(from: CGFloat(150), through: 1000, by: 10) {
            XCTAssertLessThanOrEqual(plan(width).width(titled: titled, iconOnly: iconOnly, more: 32), width, "at \(width)")
        }
    }

    func testBarsFitHalfOfDualPane() {
        let command = CommandBarView(frame: .zero)
        XCTAssertEqual(settledWidth(command, wanting: 360), 360, accuracy: 1)
        let stacks = command.subviews.compactMap { $0 as? NSStackView }
        XCTAssertEqual(stacks.count, 2)
        XCTAssertLessThanOrEqual(stacks[0].frame.maxX, 352)
        XCTAssertFalse(command.plan.hidden.isEmpty)
        command.setFrameSize(NSSize(width: 1400, height: 38))
        XCTAssertEqual(command.plan, CommandBarPlan())
        XCTAssertEqual(settledWidth(AddressBarView(frame: .zero), wanting: 360), 360, accuracy: 1)
        // Room to spare: button widths come from the system and differ between macOS versions.
        XCTAssertLessThanOrEqual(settledWidth(AddressBarView(frame: .zero), wanting: 100), 330)
    }

    func testIconOnlyButtonKeepsItsSpokenName() {
        let button = HoverButton(symbol: "plus", title: "New ▾", toolTip: "Create a new item", target: nil, action: nil)
        button.showsTitle = false
        XCTAssertEqual(button.imagePosition, .imageOnly)
        XCTAssertEqual(button.accessibilityLabel(), "New")
        button.showsTitle = true
        XCTAssertEqual(button.imagePosition, .imageLeading)
    }

    // MARK: Details and archives

    func testLongNamesShowAnEllipsisUnlessEditing() {
        let cell = NameCellView(identifier: NSUserInterfaceItemIdentifier("name"))
        XCTAssertEqual(cell.textField?.cell?.isScrollable, false)
        XCTAssertEqual(cell.textField?.lineBreakMode, .byTruncatingTail)
        cell.setEditing(true)
        XCTAssertEqual(cell.textField?.cell?.isScrollable, true)
        cell.setEditing(false)
        XCTAssertEqual(cell.textField?.cell?.isScrollable, false)
        XCTAssertEqual(cell.textField?.lineBreakMode, .byTruncatingTail)
    }

    private func entry(_ path: String, isDirectory: Bool = false) -> URL {
        ArchiveService.entryURL(archive: URL(fileURLWithPath: "/tmp/a.zip"), innerPath: path, isDirectory: isDirectory)
    }

    func testArchiveEntriesAreToldApart() {
        let one = entry("docs/one.txt"), two = entry("docs/two.txt")
        XCTAssertNotEqual(one.lexicalPathKey, two.lexicalPathKey)
        XCTAssertNotEqual(BrowserViewController.itemKey(one), BrowserViewController.itemKey(two))
        let file = URL(fileURLWithPath: "/tmp/one.txt")
        XCTAssertEqual(BrowserViewController.itemKey(file), file.path)
    }

    func testArchiveEntriesGetTheIconOfTheirType() {
        let folder = IconCache.icon(for: entry("docs", isDirectory: true))
        XCTAssertTrue(folder === IconCache.icon(for: entry("other", isDirectory: true)))
        XCTAssertFalse(folder === IconCache.icon(for: entry("docs/one.txt")))
        XCTAssertTrue(IconCache.icon(for: entry("a/x.png")) === IconCache.icon(for: entry("b/y.png")))
        XCTAssertNotNil(IconCache.cachedIcon(for: entry("docs", isDirectory: true)))
    }

    // MARK: Dialogs

    func testLongFooterCheckBoxGetsItsOwnLine() {
        XCTAssertTrue(ExplorerDialog.accessoryFits(100, buttons: 180, width: 460))
        XCTAssertFalse(ExplorerDialog.accessoryFits(210, buttons: 260, width: 460))
    }

    func testFolderOptionsStaysOnTheScreen() {
        XCTAssertEqual(SettingsWindowController.contentHeight(page: 740, chrome: 104, available: 1300), 844)
        XCTAssertEqual(SettingsWindowController.contentHeight(page: 740, chrome: 104, available: 690), 690)
        XCTAssertEqual(SettingsWindowController.contentHeight(page: 100, chrome: 104, available: 1300), 360)
    }

    func testDriveProperties() {
        func drive(ejectable: Bool = false, network: Bool = false) -> VolumeInfo {
            VolumeInfo(url: URL(fileURLWithPath: "/"), name: "Disk", totalCapacity: 1000, availableCapacity: 250,
                       isRoot: true, isEjectable: ejectable, isNetwork: network)
        }
        XCTAssertEqual(drive().usedCapacity, 750)
        XCTAssertEqual(drive().typeDescription, String(localized: "Local Disk"))
        XCTAssertEqual(drive(ejectable: true).typeDescription, String(localized: "Removable Disk"))
        XCTAssertEqual(drive(network: true).typeDescription, String(localized: "Network Drive"))
        XCTAssertNotNil(VolumeService.mountedVolumes().first { $0.isRoot }?.format)
    }

    // MARK: Languages

    func testRightToLeftLanguages() {
        XCTAssertTrue(TextDirection.isRightToLeft("ar"))
        XCTAssertFalse(TextDirection.isRightToLeft("ja"))
        XCTAssertFalse(TextDirection.isRightToLeft("pt-BR"))
        XCTAssertFalse(TextDirection.isRightToLeft(nil))
    }

    // MARK: Welcome

    func testWelcomeIsOnlyForNewUsers() {
        XCTAssertTrue(Welcome.shouldShow(settings: [:]))
        // Written before the check on every App Store launch, or by the updater.
        XCTAssertTrue(Welcome.shouldShow(settings: ["SandboxBookmarks": [Data](), "SUHasLaunchedBefore": true]))
        XCTAssertFalse(Welcome.shouldShow(settings: [Welcome.shownKey: true]))
        XCTAssertFalse(Welcome.shouldShow(settings: ["NSWindow Frame ArborBrowserWindow": "0 0 100 100 0 0 1 1"]))
        XCTAssertFalse(Welcome.shouldShow(settings: ["SavedWindows": [[String]]()]))
        XCTAssertFalse(Welcome.shouldShow(settings: ["SandboxBookmarks": [Data([1])]]))
    }

    func testOpeningTheWelcomePageChangesNoSetting() {
        let keys: [FolderOption] = [.windowsCaptionButtons, .showExtensions]
        let before = keys.map { Preferences.shared[$0] }
        let style = Preferences.shared.contextMenuStyle
        let welcome = WelcomeWindowController()
        welcome.window?.contentView?.layoutSubtreeIfNeeded()
        XCTAssertEqual(keys.map { Preferences.shared[$0] }, before)
        XCTAssertEqual(Preferences.shared.contextMenuStyle, style)
    }
}
