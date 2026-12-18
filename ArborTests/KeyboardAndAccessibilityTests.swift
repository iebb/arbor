import XCTest
@testable import Arbor

/// Shortcuts on any keyboard layout, F6 and This Mac keyboard movement, VoiceOver names, and the
/// lookups behind batch rename and Services.
final class KeyboardAndAccessibilityTests: XCTestCase {
    // MARK: Letter shortcuts

    func testShortcutsFollowTheLetterTheLayoutTypes() {
        // US: ⌘C on the C key.
        XCTAssertEqual(KeyCode.letter(characters: "c", charactersIgnoringModifiers: "c", command: true, keyCode: 8), "c")
        // Dvorak: the key where US has X types "q", so ⌘ on it is ⌘Q, never Cut.
        XCTAssertEqual(KeyCode.letter(characters: "q", charactersIgnoringModifiers: "q", command: true, keyCode: 7), "q")
        // "Dvorak – QWERTY ⌘": with ⌘ held the layout types QWERTY letters.
        XCTAssertEqual(KeyCode.letter(characters: "c", charactersIgnoringModifiers: "j", command: true, keyCode: 8), "c")
        // ⌥D types "∂"; the shortcut is still D.
        XCTAssertEqual(KeyCode.letter(characters: "∂", charactersIgnoringModifiers: "d", command: false, keyCode: 2), "d")
        // ⌃⇧N types a control character; the letter comes from the key without modifiers.
        XCTAssertEqual(KeyCode.letter(characters: "\u{0E}", charactersIgnoringModifiers: "N", command: false, keyCode: 45), "n")
    }

    func testLayoutsWithoutLatinLettersUseTheKeyPosition() {
        // Russian: the C key types "с" (Cyrillic); macOS treats ⌘ on it as ⌘C.
        XCTAssertEqual(KeyCode.letter(characters: "с", charactersIgnoringModifiers: "с", command: true, keyCode: 8), "c")
        // Keys that aren't letters never become letter shortcuts.
        XCTAssertNil(KeyCode.letter(characters: "1", charactersIgnoringModifiers: "1", command: true, keyCode: 18))
        XCTAssertNil(KeyCode.letter(characters: nil, charactersIgnoringModifiers: nil, command: false, keyCode: 8))
    }

    // MARK: F6

    func testF6CyclesAddressBarNavigationPaneAndFileList() {
        let all: Set<FocusArea> = [.addressBar, .navigationPane, .content]
        XCTAssertEqual(FocusArea.next(after: nil, backward: false, available: all), .addressBar)
        XCTAssertEqual(FocusArea.next(after: .addressBar, backward: false, available: all), .navigationPane)
        XCTAssertEqual(FocusArea.next(after: .navigationPane, backward: false, available: all), .content)
        XCTAssertEqual(FocusArea.next(after: .content, backward: false, available: all), .addressBar)
        XCTAssertEqual(FocusArea.next(after: .addressBar, backward: true, available: all), .content)
        // A hidden navigation pane is skipped.
        XCTAssertEqual(FocusArea.next(after: .addressBar, backward: false, available: [.addressBar, .content]), .content)
    }

    // MARK: This Mac

    /// Three tiles per row: 0 1 2 / 3 4 5 / 6.
    private let grid: [CGRect] = (0..<7).map { index in
        CGRect(x: CGFloat(index % 3) * 244, y: CGFloat(index / 3) * 66, width: 236, height: 58)
    }

    func testArrowKeysMoveBetweenThisMacTiles() {
        XCTAssertEqual(TileNavigation.next(from: nil, frames: grid, direction: .down), 0)
        XCTAssertEqual(TileNavigation.next(from: 1, frames: grid, direction: .down), 4)
        XCTAssertEqual(TileNavigation.next(from: 4, frames: grid, direction: .up), 1)
        XCTAssertEqual(TileNavigation.next(from: 5, frames: grid, direction: .down), 6)  // nearest tile in a short row
        XCTAssertEqual(TileNavigation.next(from: 6, frames: grid, direction: .down), 6)  // nothing below
        XCTAssertEqual(TileNavigation.next(from: 0, frames: grid, direction: .up), 0)
        XCTAssertEqual(TileNavigation.next(from: 2, frames: grid, direction: .right), 3)
        XCTAssertEqual(TileNavigation.next(from: 0, frames: grid, direction: .left), 0)
        XCTAssertEqual(TileNavigation.next(from: 3, frames: grid, direction: .last), 6)
        XCTAssertEqual(TileNavigation.next(from: 3, frames: grid, direction: .first), 0)
        XCTAssertNil(TileNavigation.next(from: nil, frames: [], direction: .down))
    }

    // MARK: VoiceOver

    func testIconButtonsAreNamedWithoutTheirShortcut() {
        XCTAssertEqual(HoverButton.spokenName(fromToolTip: "Cut (⌘X)"), "Cut")
        XCTAssertEqual(HoverButton.spokenName(fromToolTip: "Refresh (F5)"), "Refresh")
        XCTAssertEqual(HoverButton.spokenName(fromToolTip: "Delete (Del or ⌘⌫)"), "Delete")
        XCTAssertEqual(HoverButton.spokenName(fromToolTip: "切り取り（⌘X）"), "切り取り")
        XCTAssertEqual(HoverButton.spokenName(fromToolTip: "Share"), "Share")
        XCTAssertEqual(HoverButton.spokenName(fromToolTip: "Hide protected files (Recommended)"), "Hide protected files (Recommended)")
        let button = HoverButton(symbol: "scissors", toolTip: "Cut (⌘X)", target: nil, action: nil)
        XCTAssertEqual(button.accessibilityLabel(), "Cut")
    }

    // MARK: Services

    func testServiceWithSeveralContextsShowsWhenAnyMatches() {
        let provider = URL(fileURLWithPath: "/tmp/Tool.app")
        let contexts: Set<String> = ["*", "com.apple.finder", "io.github.iebb.arbor"]
        func entry(_ context: Any) -> [String: Any] {
            ["NSMenuItem": ["default": "Do it"], "NSMessage": "run", "NSSendFileTypes": ["public.item"], "NSRequiredContext": context]
        }
        let finderOrBrowser = entry([["NSApplicationIdentifier": "com.example.browser"], ["NSApplicationIdentifier": "com.apple.finder"]])
        XCTAssertNotNil(MacServices.parse(finderOrBrowser, bundleID: "x", providerURL: provider, allowedContexts: contexts))
        let otherAppsOnly = entry([["NSApplicationIdentifier": "com.example.browser"], ["NSApplicationIdentifier": ["com.example.mail"]]])
        XCTAssertNil(MacServices.parse(otherAppsOnly, bundleID: "x", providerURL: provider, allowedContexts: contexts))
        let noAppNamed = entry(["NSTextLanguage": "en"])
        XCTAssertNotNil(MacServices.parse(noAppNamed, bundleID: "x", providerURL: provider, allowedContexts: contexts))
    }

    // MARK: Menus

    func testLazySubmenuFillsOnceWhenOpened() {
        var fills = 0
        let menu = LazyMenu { menu in
            fills += 1
            menu.insertItem(NSMenuItem(title: "App", action: nil, keyEquivalent: ""), at: 0)
        }
        menu.addItem(NSMenuItem(title: "Choose another app…", action: nil, keyEquivalent: ""))
        XCTAssertEqual(fills, 0)
        XCTAssertTrue(menu.delegate === menu)
        menu.delegate?.menuNeedsUpdate?(menu)
        menu.delegate?.menuNeedsUpdate?(menu)
        XCTAssertEqual(fills, 1)
        XCTAssertEqual(menu.items.map(\.title), ["App", "Choose another app…"])
    }

    // MARK: Batch rename

    func testRenamingThousandsOfItemsInABigFolderFindsThemQuickly() {
        let folder = URL(fileURLWithPath: "/tmp/ArborRename", isDirectory: true)
        let listed = (0..<20_000).map { folder.appendingPathComponent("file \($0).txt") }
        let renamed = stride(from: 0, to: 20_000, by: 10).map { listed[$0] }
        let start = Date()
        let index = PathIndex.make(listed)
        let found = renamed.compactMap { index[$0.lexicalPathKey] }
        XCTAssertEqual(found, Array(stride(from: 0, to: 20_000, by: 10)))
        XCTAssertLessThan(Date().timeIntervalSince(start), 2)
        // A folder URL with a trailing slash still matches.
        XCTAssertEqual(PathIndex.make([folder])[URL(fileURLWithPath: "/tmp/ArborRename").lexicalPathKey], 0)
    }
}
