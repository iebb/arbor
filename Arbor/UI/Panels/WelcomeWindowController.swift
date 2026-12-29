import AppKit

/// Who sees the welcome page: people starting Arbor for the first time, once.
enum Welcome {
    static let shownKey = "WelcomeShown"

    /// `settings` are Arbor's own saved settings. Someone who has used Arbor before has a saved window, a
    /// saved list of windows or (App Store) folder access, even if they never changed an option.
    static func shouldShow(settings: [String: Any]) -> Bool {
        if settings[shownKey] as? Bool == true { return false }
        if settings["SavedWindows"] != nil { return false }
        if let access = settings["SandboxBookmarks"] as? [Data], !access.isEmpty { return false }
        return !settings.keys.contains { $0.hasPrefix("NSWindow Frame Arbor") || $0.hasPrefix("NSSplitView Subview Frames Arbor") }
    }

    /// What "Get started" should do about a check box: its new state when the user changed the box (and
    /// it isn't so already), otherwise nil. The setting may have been changed in Folder Options meanwhile.
    static func change(shown: Bool, now: Bool, live: Bool) -> Bool? {
        now != shown && now != live ? now : nil
    }

    /// Ask before the first window opens, because opening one saves its position.
    static var isDue: Bool {
        // The unit tests run inside the app, on machines where it has never been opened.
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil,
              let domain = Bundle.main.bundleIdentifier else { return false }
        return shouldShow(settings: UserDefaults.standard.persistentDomain(forName: domain) ?? [:])
    }
}

/// The first-launch page: window buttons, right-click menu, file name extensions, and two things to turn
/// on. Every choice starts at its current setting, so "Get started" alone changes nothing.
///
/// The looks change at once, so the folder window behind shows the result. The check boxes reach outside
/// Arbor, so they wait for "Get started".
final class WelcomeWindowController: NSWindowController, NSWindowDelegate {
    private static let innerWidth: CGFloat = 560
    private let finderBox = NSButton(checkboxWithTitle: String(localized: "Use Arbor instead of Finder"), target: nil, action: nil)
    private let loginBox = NSButton(checkboxWithTitle: String(localized: "Open Arbor at login"), target: nil, action: nil)
    private var refreshers: [() -> Void] = []
    /// How the check boxes were set when the page opened.
    private var shown = (finder: false, login: false)

    init() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 600, height: 500), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = String(localized: "Welcome to Arbor")
        window.isReleasedWhenClosed = false
        window.tabbingMode = .disallowed
        super.init(window: window)
        window.delegate = self
        build()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func present() {
        UserDefaults.standard.set(true, forKey: Welcome.shownKey)
        if window?.isVisible != true {
            shown = (isFileViewer, LoginItem.isEnabled)
            finderBox.state = shown.finder ? .on : .off
            loginBox.state = shown.login ? .on : .off
        }
        refresh()
        if let window, !window.isVisible {
            window.contentView?.layoutSubtreeIfNeeded()
            if let size = window.contentView?.fittingSize { window.setContentSize(size) }
            window.center()
        }
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }

    private var isFileViewer: Bool {
        Edition.canSetDefaultFolderViewer && DefaultFileManager.fileViewer.standardizedFileURL == Bundle.main.bundleURL.standardizedFileURL
    }

    private func refresh() { refreshers.forEach { $0() } }

    // MARK: Layout

    private func build() {
        let icon = NSImageView(image: NSApp.applicationIconImage)
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 56).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 56).isActive = true
        let heading = NSStackView(views: [
            NSTextField.label(String(localized: "Welcome to Arbor"), size: 20, weight: .semibold),
            Self.note(String(localized: "Choose how Arbor looks and works, or just press Get started."), size: 13, width: 490),
        ])
        heading.orientation = .vertical
        heading.alignment = .leading
        heading.spacing = 3
        let header = NSStackView(views: [icon, heading])
        header.spacing = 14

        let pictures = NSStackView(views: [
            pictureChoice(String(localized: "Mac style, on the left"), windowsStyle: false),
            pictureChoice(String(localized: "Windows style, on the right"), windowsStyle: true),
        ])
        pictures.distribution = .fillEqually
        pictures.spacing = 14

        let menus = section(String(localized: "Right-click menu"), [
            radio(String(localized: "Full menu"), isOn: { Preferences.shared.contextMenuStyle != .compact }) {
                if Preferences.shared.contextMenuStyle == .compact { Preferences.shared.contextMenuStyle = .grouped }
            },
            radio(String(localized: "Windows 11 short menu"), isOn: { Preferences.shared.contextMenuStyle == .compact }) {
                Preferences.shared.contextMenuStyle = .compact
            },
        ])
        let extensions = section(String(localized: "File name extensions"), [
            radio(String(localized: "Hide (Report)"), isOn: { !Preferences.shared.showExtensions }) { Preferences.shared.showExtensions = false },
            radio(String(localized: "Show (Report.docx)"), isOn: { Preferences.shared.showExtensions }) { Preferences.shared.showExtensions = true },
        ])
        let columns = NSStackView(views: [menus, extensions])
        columns.distribution = .fillEqually
        columns.alignment = .top
        columns.spacing = 14

        var rows: [NSView] = [header, section(String(localized: "Window buttons"), [pictures], fill: true), columns]
        if Edition.isAppStore {
            // Only says what to expect: access is asked for when a folder is opened, not here.
            rows.append(section(String(localized: "Folder access"), [
                Self.note(String(localized: "The App Store version sees only the folders you allow. Arbor asks the first time you open a folder."), width: 536),
            ]))
        }

        for box in [finderBox, loginBox] { box.font = .systemFont(ofSize: 13) }
        var extras: [NSView] = []
        if Edition.canSetDefaultFolderViewer {
            let detail = Self.note(String(localized: "“Show in Finder” in other apps then opens Arbor. macOS keeps Finder for the Desktop and the Dock."), width: 510)
            let indented = NSStackView(views: [detail])
            indented.edgeInsets = NSEdgeInsets(top: 0, left: 20, bottom: 4, right: 0)
            extras = [finderBox, indented]
        }
        rows.append(section(nil, extras + [loginBox]))

        let start = ClosureButton(title: String(localized: "Get started")) { [weak self] in self?.finish() }
        start.keyEquivalent = "\r"
        start.widthAnchor.constraint(greaterThanOrEqualToConstant: 110).isActive = true
        let hint = Self.note(String(localized: "You can change these later in Folder Options."), width: 380)
        let footer = NSView()
        hint.translatesAutoresizingMaskIntoConstraints = false
        footer.addSubview(hint)
        footer.addSubview(start)
        NSLayoutConstraint.activate([
            hint.leadingAnchor.constraint(equalTo: footer.leadingAnchor),
            hint.centerYAnchor.constraint(equalTo: footer.centerYAnchor),
            hint.trailingAnchor.constraint(lessThanOrEqualTo: start.leadingAnchor, constant: -12),
            start.trailingAnchor.constraint(equalTo: footer.trailingAnchor),
            start.topAnchor.constraint(equalTo: footer.topAnchor),
            start.bottomAnchor.constraint(equalTo: footer.bottomAnchor),
            footer.heightAnchor.constraint(greaterThanOrEqualTo: hint.heightAnchor),
        ])
        rows.append(footer)

        let stack = NSStackView(views: rows)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        let content = WindowBackgroundView()
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16),
            stack.widthAnchor.constraint(equalToConstant: Self.innerWidth),
        ])
        for row in rows { row.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true }
        window?.contentView = content
        window?.initialFirstResponder = start
    }

    /// A heading above a bordered card, as in Folder Options.
    private func section(_ title: String?, _ rows: [NSView], fill: Bool = false) -> NSView {
        let card = BorderedCardView()
        let inner = NSStackView(views: rows)
        inner.orientation = .vertical
        inner.alignment = .leading
        inner.spacing = 7
        inner.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(inner)
        NSLayoutConstraint.activate([
            inner.topAnchor.constraint(equalTo: card.topAnchor, constant: 11),
            inner.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -11),
            inner.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            inner.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
        ])
        for row in rows {
            (fill ? row.widthAnchor.constraint(equalTo: inner.widthAnchor) : row.widthAnchor.constraint(lessThanOrEqualTo: inner.widthAnchor)).isActive = true
        }
        guard let title else { return card }
        let stack = NSStackView(views: [NSTextField.label(title, size: 12, weight: .semibold), card])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 5
        card.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        return stack
    }

    private func radio(_ title: String, isOn: @escaping () -> Bool, choose: @escaping () -> Void) -> NSButton {
        let button = ClosureButton(radioButtonWithTitle: title)
        button.font = .systemFont(ofSize: 13)
        button.handler = { [weak self] in
            choose()
            self?.refresh()
        }
        refreshers.append { [weak button] in button?.state = isOn() ? .on : .off }
        return button
    }

    /// A small drawing of a window over its radio button; clicking either chooses it.
    private func pictureChoice(_ title: String, windowsStyle: Bool) -> NSView {
        let isOn = { Preferences.shared[.windowsCaptionButtons] == windowsStyle }
        let button = radio(title, isOn: isOn) { Preferences.shared[.windowsCaptionButtons] = windowsStyle }
        let picture = WindowButtonsPicture(windowsStyle: windowsStyle)
        picture.onClick = { [weak button] in button?.performClick(nil) }
        refreshers.append { [weak picture] in picture?.isSelected = isOn() }
        let stack = NSStackView(views: [picture, button])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 8
        picture.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        return stack
    }

    private static func note(_ text: String, size: CGFloat = 11.5, width: CGFloat) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = .systemFont(ofSize: size)
        label.textColor = .secondaryLabelColor
        label.preferredMaxLayoutWidth = width
        label.isSelectable = false
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }

    // MARK: Finish

    private func finish() {
        let useArbor = Welcome.change(shown: shown.finder, now: finderBox.state == .on, live: isFileViewer)
        let openAtLogin = Welcome.change(shown: shown.login, now: loginBox.state == .on, live: LoginItem.isEnabled)
        window?.close()
        if Edition.canSetDefaultFolderViewer, let useArbor {
            DefaultFileManager.make(useArbor ? Bundle.main.bundleURL : DefaultFileManager.finder) { error in
                if let error { FileOperationService.shared.present(error, window: AppDelegate.shared.frontmostBrowser?.view.window) }
            }
        }
        if let openAtLogin, let problem = LoginItem.set(openAtLogin) {
            let alert = NSAlert()
            alert.messageText = String(localized: "Arbor couldn't change Open at login.")
            alert.informativeText = problem
            alert.runModal()
        }
    }
}

/// A miniature folder window with the Mac's three round buttons on the left, or Windows' minimize,
/// maximize and close on the right (mirrored, like the real ones, in right-to-left languages).
final class WindowButtonsPicture: NSView {
    private let windowsStyle: Bool
    var onClick: (() -> Void)?
    var isSelected = false { didSet { needsDisplay = true } }

    init(windowsStyle: Bool) {
        self.windowsStyle = windowsStyle
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: 104).isActive = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // The radio button below carries the name and the state, so VoiceOver skips the picture.
    override func isAccessibilityElement() -> Bool { false }
    override var isFlipped: Bool { true }
    override func mouseDown(with event: NSEvent) { onClick?() }

    override func draw(_ dirtyRect: NSRect) {
        let frame = bounds.insetBy(dx: 1, dy: 1)
        let radius = ArborMetrics.cardCornerRadius
        let outline = NSBezierPath(roundedRect: frame, xRadius: radius, yRadius: radius)
        NSGraphicsContext.saveGraphicsState()
        outline.addClip()
        if userInterfaceLayoutDirection == .rightToLeft {
            let flip = NSAffineTransform()
            flip.translateX(by: bounds.width, yBy: 0)
            flip.scaleX(by: -1, yBy: 1)
            flip.concat()
        }
        NSColor.textBackgroundColor.setFill()
        frame.fill()
        let titleBar = NSRect(x: frame.minX, y: frame.minY, width: frame.width, height: 24)
        NSColor.windowBackgroundColor.setFill()
        titleBar.fill()
        NSRect(x: frame.minX, y: titleBar.maxY, width: 66, height: frame.height).fill()
        NSColor.separatorColor.setFill()
        NSRect(x: frame.minX, y: titleBar.maxY, width: frame.width, height: 1).fill()
        // A few files in the list and the navigation pane.
        NSColor.quaternaryLabelColor.setFill()
        for row in 0..<4 {
            let y = titleBar.maxY + 13 + CGFloat(row) * 16
            for (x, width) in [(12.0, 42.0), (80.0, 10.0), (96.0, [92.0, 64.0, 108.0, 76.0][row])] {
                NSBezierPath(roundedRect: NSRect(x: frame.minX + x, y: y, width: width, height: 6), xRadius: 2, yRadius: 2).fill()
            }
        }
        windowsStyle ? drawCaptionButtons(in: titleBar) : drawTrafficLights(in: titleBar)
        NSGraphicsContext.restoreGraphicsState()

        (isSelected ? NSColor.controlAccentColor : NSColor.separatorColor).setStroke()
        outline.lineWidth = isSelected ? 2 : 1
        outline.stroke()
    }

    private func drawTrafficLights(in bar: NSRect) {
        for (index, color) in [NSColor.systemRed, .systemYellow, .systemGreen].enumerated() {
            color.setFill()
            NSBezierPath(ovalIn: NSRect(x: bar.minX + 10 + CGFloat(index) * 15, y: bar.midY - 4.5, width: 9, height: 9)).fill()
        }
    }

    private func drawCaptionButtons(in bar: NSRect) {
        let size: CGFloat = 8
        let path = NSBezierPath()
        path.lineWidth = 1
        func glyph(_ index: Int) -> NSRect {
            NSRect(x: (bar.maxX - 14 - CGFloat(2 - index) * 26 - size / 2).rounded() + 0.5, y: (bar.midY - size / 2).rounded() + 0.5, width: size, height: size)
        }
        let minimize = glyph(0), maximize = glyph(1), close = glyph(2)
        path.move(to: NSPoint(x: minimize.minX, y: minimize.midY))
        path.line(to: NSPoint(x: minimize.maxX, y: minimize.midY))
        path.appendRect(maximize)
        path.move(to: close.origin)
        path.line(to: NSPoint(x: close.maxX, y: close.maxY))
        path.move(to: NSPoint(x: close.minX, y: close.maxY))
        path.line(to: NSPoint(x: close.maxX, y: close.minY))
        NSColor.labelColor.setStroke()
        path.stroke()
    }
}
