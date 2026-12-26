import AppKit

/// Windows 11's caption buttons (Minimize, Maximize / Restore Down, Close) at the right of the title
/// bar. Shown instead of the traffic lights when Folder Options › View › "Windows-style window
/// buttons" is on; `BrowserWindowController.applyWindowButtonsPreference()` swaps them.
final class CaptionButtonsController: NSTitlebarAccessoryViewController {
    static let buttonWidth: CGFloat = 46

    override func loadView() {
        let kinds = CaptionButton.Kind.allCases
        let container = NSView(frame: NSRect(x: 0, y: 0, width: Self.buttonWidth * CGFloat(kinds.count), height: 28))
        // In a right-to-left language Windows mirrors the title bar, so Close is at the outer left edge.
        let ordered = NSApp.userInterfaceLayoutDirection == .rightToLeft ? kinds.reversed() : kinds
        for (index, kind) in ordered.enumerated() {
            let button = CaptionButton(kind)
            button.frame = NSRect(x: Self.buttonWidth * CGFloat(index), y: 0, width: Self.buttonWidth, height: container.bounds.height)
            button.autoresizingMask = [.height]
            container.addSubview(button)
        }
        view = container
    }

    init() {
        super.init(nibName: nil, bundle: nil)
        // Set before the window reads it; the default (.bottom) adds a band under the title bar.
        layoutAttribute = .trailing
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

/// One caption button, drawn the way Windows 11 draws them: a flat glyph, a faint grey hover, and a
/// red Close on hover. Glyphs dim while the window isn't the key window, as on Windows.
final class CaptionButton: NSView {
    enum Kind: CaseIterable { case minimize, maximize, close }

    let kind: Kind
    private var isHovering = false { didSet { needsDisplay = true } }
    private var isPressed = false { didSet { needsDisplay = true } }
    private var observers: [NSObjectProtocol] = []

    init(_ kind: Kind) {
        self.kind = kind
        super.init(frame: .zero)
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
        updateLabels()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    deinit { observers.forEach(NotificationCenter.default.removeObserver) }

    /// Maximize turns into Restore Down while the window fills the screen.
    private var showsRestore: Bool { kind == .maximize && (window?.isZoomed == true || isFullScreen) }
    private var isFullScreen: Bool { window?.styleMask.contains(.fullScreen) == true }

    private var title: String {
        switch kind {
        case .minimize: return String(localized: "caption.minimize", defaultValue: "Minimize")
        case .maximize where showsRestore: return String(localized: "caption.restore", defaultValue: "Restore Down")
        case .maximize: return String(localized: "caption.maximize", defaultValue: "Maximize")
        case .close: return String(localized: "caption.close", defaultValue: "Close")
        }
    }

    private func updateLabels() {
        toolTip = title
        setAccessibilityLabel(title)
        needsDisplay = true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        guard let window else { return }
        let names: [Notification.Name] = [
            NSWindow.didBecomeKeyNotification, NSWindow.didResignKeyNotification, NSWindow.didResizeNotification,
            NSWindow.didEnterFullScreenNotification, NSWindow.didExitFullScreenNotification,
        ]
        for name in names {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak self] _ in
                self?.updateLabels()
            })
        }
        updateLabels()
    }

    // MARK: Mouse

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
    }

    override func mouseEntered(with event: NSEvent) { isHovering = true }
    override func mouseExited(with event: NSEvent) { isHovering = false }
    override var mouseDownCanMoveWindow: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) { isPressed = true }

    override func mouseDragged(with event: NSEvent) {
        isPressed = bounds.contains(convert(event.locationInWindow, from: nil))
    }

    override func mouseUp(with event: NSEvent) {
        let inside = bounds.contains(convert(event.locationInWindow, from: nil))
        isPressed = false
        if inside { perform() }
    }

    override func accessibilityPerformPress() -> Bool {
        perform()
        return true
    }

    private func perform() {
        guard let window else { return }
        switch kind {
        case .minimize:
            window.performMiniaturize(nil)
        case .maximize:
            // Windows' Maximize fills the screen; on a Mac that's Zoom. A full-screen window leaves full screen.
            if isFullScreen { window.toggleFullScreen(nil) } else { window.performZoom(nil) }
        case .close:
            isHovering = false
            window.performClose(nil)
        }
    }

    // MARK: Drawing

    override func draw(_ dirtyRect: NSRect) {
        let isActive = window?.isKeyWindow ?? false
        let red = NSColor(srgbRed: 0xC4 / 255, green: 0x2B / 255, blue: 0x1C / 255, alpha: 1)
        var glyph: NSColor = isActive ? .labelColor : .tertiaryLabelColor
        if isHovering || isPressed {
            if kind == .close {
                (isPressed ? red.withAlphaComponent(0.9) : red).setFill()
                glyph = .white
            } else {
                NSColor.labelColor.withAlphaComponent(isPressed ? 0.04 : 0.07).setFill()
                glyph = .labelColor
            }
            bounds.fill()
        }

        let scale = window?.backingScaleFactor ?? 2
        let line = 1 / scale * max(1, floor(scale))  // one device pixel on 1x, one point on Retina
        let size: CGFloat = 10
        // Snap to device pixels so the 1-pixel lines stay crisp.
        func snap(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale + line / 2 }
        let originX = snap(bounds.midX - size / 2)
        let originY = snap(bounds.midY - size / 2)
        let path = NSBezierPath()
        path.lineWidth = line
        switch kind {
        case .minimize:
            path.move(to: NSPoint(x: originX, y: originY + size / 2))
            path.line(to: NSPoint(x: originX + size, y: originY + size / 2))
        case .maximize where showsRestore:
            // Two overlapping windows: the front one bottom-left, the back one's edge top-right.
            let back: CGFloat = 2
            path.appendRoundedRect(NSRect(x: originX, y: originY, width: size - back, height: size - back), xRadius: 1, yRadius: 1)
            path.move(to: NSPoint(x: originX + back, y: originY + size))
            path.line(to: NSPoint(x: originX + size - 1, y: originY + size))
            path.appendArc(withCenter: NSPoint(x: originX + size - 1, y: originY + size - 1), radius: 1, startAngle: 90, endAngle: 0, clockwise: true)
            path.line(to: NSPoint(x: originX + size, y: originY + back))
        case .maximize:
            path.appendRoundedRect(NSRect(x: originX, y: originY, width: size, height: size), xRadius: 1, yRadius: 1)
        case .close:
            path.move(to: NSPoint(x: originX, y: originY))
            path.line(to: NSPoint(x: originX + size, y: originY + size))
            path.move(to: NSPoint(x: originX, y: originY + size))
            path.line(to: NSPoint(x: originX + size, y: originY))
        }
        glyph.setStroke()
        path.stroke()
    }
}
