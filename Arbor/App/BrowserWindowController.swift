import AppKit

/// A browser window. Each macOS tab is its own window in the same tab group, like Explorer tabs.
/// Supports optional Dual-Pane mode (`⌥⌘2`) with a second side-by-side `BrowserViewController`.
final class BrowserWindowController: NSWindowController, NSWindowDelegate {
    static let tabbingIdentifier = "ArborBrowser"
    let browser: BrowserViewController
    private(set) var secondaryBrowser: BrowserViewController?
    private let splitController = NSSplitViewController()
    private var secondaryItem: NSSplitViewItem?
    private var captionButtons: CaptionButtonsController?

    var isDualPaneVisible: Bool {
        secondaryItem != nil && secondaryItem?.isCollapsed == false
    }

    /// Returns whichever pane currently holds keyboard focus (or the primary pane by default).
    var activeBrowser: BrowserViewController {
        if let secondary = secondaryBrowser, isDualPaneVisible,
           let responder = window?.firstResponder as? NSView,
           responder.isDescendant(of: secondary.view) {
            return secondary
        }
        return browser
    }

    init(location: Location, select: [URL] = []) {
        browser = BrowserViewController(location: location, select: select)
        splitController.splitView.isVertical = true
        splitController.splitView.dividerStyle = .thin
        let primaryItem = NSSplitViewItem(viewController: browser)
        primaryItem.minimumThickness = 360
        splitController.addSplitViewItem(primaryItem)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1180, height: 720),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.contentViewController = splitController
        window.setContentSize(NSSize(width: 1180, height: 720))
        window.minSize = NSSize(width: 640, height: 400)
        window.tabbingMode = Preferences.shared.enableTabs ? .preferred : .disallowed
        window.tabbingIdentifier = Self.tabbingIdentifier
        window.isReleasedWhenClosed = false
        super.init(window: window)
        window.delegate = self
        window.setFrameAutosaveName("ArborBrowserWindow")
        // The saved size may be from a bigger display, or from a version that let a window outgrow the screen.
        let fitted = WindowFrame.fitted(window.frame, to: NSScreen.screens.map(\.visibleFrame))
        if fitted != window.frame { window.setFrame(fitted, display: false) }
        applyWindowButtonsPreference()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func toggleDualPane() {
        if let item = secondaryItem {
            let willShow = item.isCollapsed
            item.animator().isCollapsed = !willShow
            if willShow {
                secondaryBrowser?.presenter?.focusContent()
            } else {
                browser.presenter?.focusContent()
            }
            return
        }
        // The right pane starts without a navigation pane, so both file lists have room.
        let right = BrowserViewController(location: browser.location, isSecondary: true)
        secondaryBrowser = right
        let item = NSSplitViewItem(viewController: right)
        item.minimumThickness = 360
        item.canCollapse = true
        secondaryItem = item
        splitController.addSplitViewItem(item)
        if let width = window?.contentView?.bounds.width, width > 720 {
            splitController.splitView.setPosition(width / 2, ofDividerAt: 0)
        }
    }

    func focusOtherPane() {
        guard isDualPaneVisible, let secondary = secondaryBrowser else { return }
        let target = activeBrowser === browser ? secondary : browser
        target.presenter?.focusContent()
        target.updateChrome()
    }

    func applyTabbingPreference() {
        let enabled = Preferences.shared.enableTabs
        window?.tabbingMode = enabled ? .preferred : .disallowed
        if !enabled, let window, window.tabGroup?.isTabBarVisible == true, (window.tabbedWindows?.count ?? 1) <= 1 {
            window.toggleTabBar(nil)
        }
    }

    /// Windows-style caption buttons on the right instead of the traffic lights (off by default).
    func applyWindowButtonsPreference() {
        guard let window else { return }
        let useWindowsButtons = Preferences.shared[.windowsCaptionButtons]
        for kind in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            window.standardWindowButton(kind)?.isHidden = useWindowsButtons
        }
        if useWindowsButtons, captionButtons == nil {
            let controller = CaptionButtonsController()
            window.addTitlebarAccessoryViewController(controller)
            captionButtons = controller
        } else if !useWindowsButtons, let controller = captionButtons,
                  let index = window.titlebarAccessoryViewControllers.firstIndex(of: controller) {
            window.removeTitlebarAccessoryViewController(at: index)
            captionButtons = nil
        }
    }

    /// The "+" button in the tab bar.
    override func newWindowForTab(_ sender: Any?) {
        AppDelegate.shared.openTab(Preferences.shared.startLocation.location, from: window)
    }

    func windowWillReturnUndoManager(_ window: NSWindow) -> UndoManager? {
        FileOperationService.shared.undoManager
    }

    func windowDidBecomeKey(_ notification: Notification) {
        FileClipboard.shared.checkForExternalChanges()
        activeBrowser.updateCommandStates()
    }

    func windowWillClose(_ notification: Notification) {
        AppDelegate.shared.windowControllerDidClose(self)
    }
}

/// Keeps restored windows on the screen.
enum WindowFrame {
    /// `frame` made no larger than the screen it's mostly on (the first one if it's on none), and moved
    /// inside it if it had to shrink or can't be seen at all. A window that fits stays where it was.
    static func fitted(_ frame: NSRect, to screens: [NSRect]) -> NSRect {
        func overlap(_ screen: NSRect) -> CGFloat {
            let shared = screen.intersection(frame)
            return shared.isNull ? 0 : shared.width * shared.height
        }
        guard let main = screens.first else { return frame }
        let best = screens.max { overlap($0) < overlap($1) } ?? main
        let isVisible = overlap(best) > 0
        let screen = isVisible ? best : main
        guard !isVisible || frame.width > screen.width || frame.height > screen.height else { return frame }
        var result = frame
        result.size.width = min(frame.width, screen.width)
        result.size.height = min(frame.height, screen.height)
        result.origin.x = min(max(frame.minX, screen.minX), screen.maxX - result.width)
        result.origin.y = min(max(frame.minY, screen.minY), screen.maxY - result.height)
        return result
    }
}
