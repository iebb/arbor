import AppKit

// Explorer's file-conflict dialogs: "Replace or Skip Files", the side-by-side "File Conflict"
// comparison, "Confirm Folder Replace", and the warning for replacing on a drive without a Trash.

/// A modal Windows-style dialog: title bar, content area, and a footer strip with right-aligned buttons.
class ExplorerDialog: NSObject, NSWindowDelegate {
    let panel: NSPanel
    let content = NSStackView()
    private let footer = DialogFooterView()
    private let footerButtons = NSStackView()
    private(set) var footerAccessory: NSView?
    private let width: CGFloat
    private var footerButtonsTop: NSLayoutConstraint!
    private var result: NSApplication.ModalResponse = .cancel

    init(title: String, width: CGFloat = 480) {
        self.width = width
        panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: width, height: 200), styleMask: [.titled, .closable], backing: .buffered, defer: true)
        panel.title = title
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        super.init()
        panel.delegate = self

        content.orientation = .vertical
        content.alignment = .leading
        content.spacing = 10
        content.edgeInsets = NSEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)
        content.translatesAutoresizingMaskIntoConstraints = false
        footerButtons.orientation = .horizontal
        footerButtons.spacing = 8
        footerButtons.translatesAutoresizingMaskIntoConstraints = false
        footer.addSubview(footerButtons)

        let root = WindowBackgroundView()
        root.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(content)
        root.addSubview(footer)
        footerButtonsTop = footerButtons.topAnchor.constraint(equalTo: footer.topAnchor, constant: 12)
        NSLayoutConstraint.activate([
            root.widthAnchor.constraint(equalToConstant: width),
            content.topAnchor.constraint(equalTo: root.topAnchor),
            content.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            footer.topAnchor.constraint(equalTo: content.bottomAnchor),
            footer.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            footer.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            footer.bottomAnchor.constraint(equalTo: root.bottomAnchor),
            footerButtonsTop,
            footerButtons.bottomAnchor.constraint(equalTo: footer.bottomAnchor, constant: -12),
            footerButtons.trailingAnchor.constraint(equalTo: footer.trailingAnchor, constant: -20),
        ])
        panel.contentView = root
    }

    /// Adds a content row that spans the dialog's inner width.
    func addRow(_ view: NSView, spacingAfter: CGFloat? = nil) {
        view.translatesAutoresizingMaskIntoConstraints = false
        content.addArrangedSubview(view)
        view.widthAnchor.constraint(equalTo: content.widthAnchor, constant: -40).isActive = true
        if let spacingAfter { content.setCustomSpacing(spacingAfter, after: view) }
    }

    @discardableResult
    func addButton(_ title: String, response: NSApplication.ModalResponse, isDefault: Bool = false, isCancel: Bool = false) -> NSButton {
        let button = ClosureButton(title: title) { [weak self] in self?.finish(response) }
        button.bezelStyle = .push
        button.widthAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
        if isDefault { button.keyEquivalent = "\r" }
        if isCancel { button.keyEquivalent = "\u{1b}" }
        footerButtons.addArrangedSubview(button)
        return button
    }

    /// A control at the leading end of the footer (Explorer puts "Do this for all" and similar there).
    func setFooterAccessory(_ view: NSView) {
        footerAccessory = view
        view.translatesAutoresizingMaskIntoConstraints = false
        footer.addSubview(view)
        view.leadingAnchor.constraint(equalTo: footer.leadingAnchor, constant: 20).isActive = true
    }

    /// Whether the accessory fits on the buttons' line without being cut off.
    static func accessoryFits(_ accessory: CGFloat, buttons: CGFloat, width: CGFloat) -> Bool {
        20 + accessory + 12 + buttons + 20 <= width
    }

    /// Places the accessory once all the buttons are there: beside them, or on a line of its own above
    /// them when the text is too long (most languages need that in the narrower dialogs).
    private func placeFooterAccessory() {
        guard let view = footerAccessory else { return }
        if Self.accessoryFits(view.fittingSize.width, buttons: footerButtons.fittingSize.width, width: width) {
            view.centerYAnchor.constraint(equalTo: footerButtons.centerYAnchor).isActive = true
        } else {
            footerButtonsTop.isActive = false
            NSLayoutConstraint.activate([
                view.topAnchor.constraint(equalTo: footer.topAnchor, constant: 12),
                view.trailingAnchor.constraint(lessThanOrEqualTo: footer.trailingAnchor, constant: -20),
                footerButtons.topAnchor.constraint(equalTo: view.bottomAnchor, constant: 10),
            ])
        }
    }

    func finish(_ response: NSApplication.ModalResponse) {
        result = response
        NSApp.stopModal(withCode: response)
        panel.orderOut(nil)
        // A click from VoiceOver or another accessibility client isn't an event, so the modal loop
        // wouldn't notice the stop until the next one (and the *next* dialog would close at once).
        // A no-op event ends this session now.
        if let wake = NSEvent.otherEvent(with: .applicationDefined, location: .zero, modifierFlags: [], timestamp: 0,
                                         windowNumber: 0, context: nil, subtype: 0, data1: 0, data2: 0) {
            NSApp.postEvent(wake, atStart: false)
        }
    }

    func runModal() -> NSApplication.ModalResponse {
        result = .cancel
        placeFooterAccessory()
        panel.contentView?.layoutSubtreeIfNeeded()
        if let size = panel.contentView?.fittingSize { panel.setContentSize(size) }
        if let parent = NSApp.keyWindow ?? NSApp.mainWindow {
            panel.setFrameOrigin(NSPoint(x: parent.frame.midX - panel.frame.width / 2, y: parent.frame.midY - panel.frame.height / 2 + 60))
        } else {
            panel.center()
        }
        _ = NSApp.runModal(for: panel)
        return result
    }

    func windowWillClose(_ notification: Notification) {
        if NSApp.modalWindow === panel { NSApp.stopModal(withCode: .cancel) }
    }

    // MARK: Building blocks

    static func label(_ text: String, size: CGFloat = 13, weight: NSFont.Weight = .regular, color: NSColor = .labelColor) -> NSTextField {
        let field = NSTextField(wrappingLabelWithString: text)
        field.font = .systemFont(ofSize: size, weight: weight)
        field.textColor = color
        field.maximumNumberOfLines = 0
        field.setContentCompressionResistancePriority(.required, for: .vertical)
        return field
    }

    /// "Moving 3 items from Downloads to Documents" with the folder names in the accent colour.
    static func header(_ text: String, highlights: [String]) -> NSTextField {
        let field = label(text, size: 12, color: .secondaryLabelColor)
        let attributed = NSMutableAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: 12), .foregroundColor: NSColor.secondaryLabelColor])
        var start = text.startIndex
        for word in highlights where !word.isEmpty {
            guard let range = text.range(of: word, range: start..<text.endIndex) else { continue }
            attributed.addAttribute(.foregroundColor, value: NSColor.controlAccentColor, range: NSRange(range, in: text))
            start = range.upperBound
        }
        field.attributedStringValue = attributed
        return field
    }

    // MARK: Permanent replace

    /// Explorer's warning before replacing files on a drive with no Trash (network shares): the old
    /// versions can't be recovered. Returns true to go ahead.
    static func confirmPermanentReplace(names: [String]) -> Bool {
        guard let first = names.first else { return true }
        let dialog = ExplorerDialog(title: String(localized: "Replace Files"), width: 440)
        let icon = NSImageView(image: NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: nil) ?? NSImage())
        icon.symbolConfiguration = .init(pointSize: 30, weight: .regular).applying(.init(paletteColors: [.white, .systemYellow]))
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 36).isActive = true
        let message = label(names.count == 1
            ? String(localized: "Are you sure you want to permanently replace “\(first)”?")
            : String(localized: "Are you sure you want to permanently replace these \(names.count) files?"), size: 14)
        let detail = label(String(localized: "This drive doesn't have a Trash, so the files being replaced can't be recovered."), size: 12, color: .secondaryLabelColor)
        let text = NSStackView(views: [message, detail])
        text.orientation = .vertical
        text.alignment = .leading
        text.spacing = 6
        let row = NSStackView(views: [icon, text])
        row.alignment = .top
        row.spacing = 14
        dialog.addRow(row)
        dialog.addButton(String(localized: "Yes"), response: .OK, isDefault: true)
        dialog.addButton(String(localized: "No"), response: .cancel, isCancel: true)
        return dialog.runModal() == .OK
    }
}

/// The footer strip at the bottom of an Explorer dialog: a slightly different surface with a hairline.
final class DialogFooterView: NSView {
    override var wantsUpdateLayer: Bool { true }
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        translatesAutoresizingMaskIntoConstraints = false
        wantsLayer = true
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func updateLayer() {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            layer?.backgroundColor = (isDark ? NSColor(white: 1, alpha: 0.035) : NSColor(white: 0, alpha: 0.03)).cgColor
            layer?.borderColor = (isDark ? NSColor(white: 1, alpha: 0.1) : NSColor(white: 0, alpha: 0.1)).cgColor
        }
    }
    override func draw(_ dirtyRect: NSRect) {}
    override func layout() {
        super.layout()
        // A single hairline along the top edge.
        if layer?.sublayers?.first(where: { $0.name == "hairline" }) == nil {
            let line = CALayer()
            line.name = "hairline"
            layer?.addSublayer(line)
        }
        if let line = layer?.sublayers?.first(where: { $0.name == "hairline" }) {
            line.frame = CGRect(x: 0, y: bounds.height - 1, width: bounds.width, height: 1)
            line.backgroundColor = layer?.borderColor
        }
    }
}

/// Explorer's large "command link" choice: an icon and a title that highlight on hover, clicked as a
/// whole. Reachable with Tab and activated with Space or Return.
final class CommandLinkButton: NSControl {
    var onClick: (() -> Void)?
    private let iconView = NSImageView()
    private let titleLabel = NSTextField.label("", size: 13.5)
    private var hovering = false { didSet { needsDisplay = true } }
    private var pressed = false { didSet { needsDisplay = true } }

    init(symbol: String, title: String, tint: NSColor = .controlAccentColor) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        iconView.image = NSImage.symbol(symbol, size: 18, weight: .medium)
        iconView.contentTintColor = tint
        iconView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.stringValue = title
        titleLabel.lineBreakMode = .byWordWrapping
        titleLabel.maximumNumberOfLines = 2
        addSubview(iconView)
        addSubview(titleLabel)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(greaterThanOrEqualToConstant: 40),
            iconView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -12),
            titleLabel.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 9),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
        ])
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
        setAccessibilityLabel(title)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override var acceptsFirstResponder: Bool { true }
    override var canBecomeKeyView: Bool { true }
    override func accessibilityPerformPress() -> Bool { onClick?(); return true }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
    }

    override func mouseEntered(with event: NSEvent) { hovering = true }
    override func mouseExited(with event: NSEvent) { hovering = false }
    override func mouseDown(with event: NSEvent) { pressed = true }
    override func mouseUp(with event: NSEvent) {
        pressed = false
        if bounds.contains(convert(event.locationInWindow, from: nil)) { onClick?() }
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == KeyCode.space || event.keyCode == KeyCode.returnKey || event.keyCode == KeyCode.enter {
            onClick?()
        } else {
            super.keyDown(with: event)
        }
    }

    override func becomeFirstResponder() -> Bool { needsDisplay = true; return true }
    override func resignFirstResponder() -> Bool { needsDisplay = true; return true }

    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: ArborMetrics.selectionCornerRadius, yRadius: ArborMetrics.selectionCornerRadius)
        if pressed {
            NSColor.labelColor.withAlphaComponent(0.1).setFill()
            path.fill()
        } else if hovering {
            NSColor.labelColor.withAlphaComponent(0.05).setFill()
            path.fill()
        }
        if window?.firstResponder === self {
            NSColor.keyboardFocusIndicatorColor.setStroke()
            path.lineWidth = 2
            path.stroke()
        } else if hovering {
            NSColor.labelColor.withAlphaComponent(0.12).setStroke()
            path.stroke()
        }
    }
}

// MARK: - Replace or Skip Files

/// Explorer's "Replace or Skip Files": replace them all, skip them all, or decide for each file.
enum ReplaceOrSkipDialog {
    /// Asks about every file clash at once. Returns one choice per conflict, or nil to cancel.
    @MainActor
    static func resolve(_ conflicts: [TransferPlanner.FileConflict], header: String, highlights: [String], sourceFolder: URL?, destinationFolder: URL) -> [TransferPlanner.FileChoice]? {
        guard let first = conflicts.first else { return [] }
        let single = conflicts.count == 1
        let dialog = ExplorerDialog(title: String(localized: "Replace or Skip Files"))
        dialog.addRow(ExplorerDialog.header(header, highlights: highlights), spacingAfter: 8)
        dialog.addRow(ExplorerDialog.label(single
            ? String(localized: "The destination already has a file named “\(first.name)”")
            : String(localized: "The destination has \(conflicts.count) files with the same names"), size: 15), spacingAfter: 12)

        enum Choice { case replace, skip, decide }
        var choice: Choice?
        let options: [(Choice, String, String, NSColor)] = [
            (.replace, "checkmark", single ? String(localized: "Replace the file in the destination") : String(localized: "Replace the files in the destination"), .systemGreen),
            (.skip, "arrowshape.turn.up.right", single ? String(localized: "Skip this file") : String(localized: "Skip these files"), .controlAccentColor),
            (.decide, "doc.on.doc", single ? String(localized: "Compare info for both files") : String(localized: "Let me decide for each file"), .controlAccentColor),
        ]
        var buttons: [CommandLinkButton] = []
        for (value, symbol, title, tint) in options {
            let button = CommandLinkButton(symbol: symbol, title: title, tint: tint)
            button.onClick = { [weak dialog] in
                choice = value
                dialog?.finish(.OK)
            }
            dialog.addRow(button, spacingAfter: 4)
            buttons.append(button)
        }
        dialog.addButton(String(localized: "Cancel"), response: .cancel, isCancel: true)
        dialog.panel.initialFirstResponder = buttons.first

        guard dialog.runModal() == .OK, let choice else { return nil }
        switch choice {
        case .replace: return conflicts.map { _ in .replace }
        case .skip: return conflicts.map { _ in .skip }
        case .decide:
            return FileConflictDialog(conflicts, sourceFolder: sourceFolder, destinationFolder: destinationFolder).run()
        }
    }
}

// MARK: - File Conflict (compare)

/// Explorer's "File Conflict" comparison: for each clash, tick the version(s) to keep. Ticking both
/// keeps both (the copied file gets a number added); Continue stays disabled until every file has a choice.
final class FileConflictDialog: NSObject, NSTableViewDataSource, NSTableViewDelegate {
    struct Side {
        let url: URL
        let modified: Date?
        let size: Int64?
    }

    private struct Row {
        let name: String
        let source: Side
        let destination: Side
        var keepSource = false
        var keepDestination = false
        var identical: Bool {
            source.size == destination.size && source.modified.map { m in destination.modified.map { abs($0.timeIntervalSince(m)) < 2 } ?? false } ?? false
        }
    }

    private var rows: [Row]
    private let dialog: ExplorerDialog
    private let table = NSTableView()
    private let allSource = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let allDestination = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let skipIdentical = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private var continueButton: NSButton!

    init(_ conflicts: [TransferPlanner.FileConflict], sourceFolder: URL?, destinationFolder: URL) {
        func side(_ url: URL) -> Side {
            let values = try? url.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey, .isDirectoryKey])
            return Side(url: url, modified: values?.contentModificationDate, size: values?.isDirectory == true ? nil : values?.fileSize.map(Int64.init))
        }
        rows = conflicts.map { Row(name: $0.name, source: side($0.source), destination: side($0.destination)) }
        dialog = ExplorerDialog(
            title: conflicts.count == 1 ? String(localized: "1 File Conflict") : String(localized: "\(conflicts.count) File Conflicts"),
            width: 620
        )
        super.init()

        dialog.addRow(ExplorerDialog.label(String(localized: "Which files do you want to keep?"), size: 15), spacingAfter: 4)
        dialog.addRow(ExplorerDialog.label(String(localized: "If you select both versions, the copied file will have a number added to its name."), size: 12, color: .secondaryLabelColor), spacingAfter: 12)

        let sourceName = sourceFolder.map { Location.displayName(of: $0) } ?? ""
        allSource.title = String(localized: "Files from \(sourceName)")
        allDestination.title = String(localized: "Files already in \(Location.displayName(of: destinationFolder))")
        for box in [allSource, allDestination] {
            box.target = self
            box.action = #selector(toggleAll(_:))
            box.allowsMixedState = true
            box.font = .systemFont(ofSize: 12.5, weight: .semibold)
            box.translatesAutoresizingMaskIntoConstraints = false
            (box.cell as? NSButtonCell)?.lineBreakMode = .byTruncatingTail
            box.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        }
        let headers = NSView()
        headers.addSubview(allSource)
        headers.addSubview(allDestination)
        NSLayoutConstraint.activate([
            headers.heightAnchor.constraint(equalToConstant: 20),
            allSource.leadingAnchor.constraint(equalTo: headers.leadingAnchor, constant: 8),
            allSource.centerYAnchor.constraint(equalTo: headers.centerYAnchor),
            allSource.trailingAnchor.constraint(lessThanOrEqualTo: headers.centerXAnchor, constant: -8),
            allDestination.leadingAnchor.constraint(equalTo: headers.centerXAnchor, constant: 8),
            allDestination.centerYAnchor.constraint(equalTo: headers.centerYAnchor),
            allDestination.trailingAnchor.constraint(lessThanOrEqualTo: headers.trailingAnchor, constant: -8),
        ])
        dialog.addRow(headers, spacingAfter: 6)

        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("conflict"))
        table.addTableColumn(column)
        table.headerView = nil
        table.rowHeight = 86
        table.selectionHighlightStyle = .none
        table.intercellSpacing = NSSize(width: 0, height: 0)
        table.style = .plain
        table.usesAlternatingRowBackgroundColors = false
        table.dataSource = self
        table.delegate = self
        table.columnAutoresizingStyle = .uniformColumnAutoresizingStyle
        let scroll = NSScrollView()
        scroll.documentView = table
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.borderType = .noBorder
        let card = BorderedCardView()
        card.showsSurfaceFill = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: card.topAnchor, constant: 1),
            scroll.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -1),
            scroll.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 1),
            scroll.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -1),
            card.heightAnchor.constraint(equalToConstant: min(CGFloat(rows.count), 4.5) * 86 + 2),
        ])
        dialog.addRow(card)

        let identicalCount = rows.filter(\.identical).count
        if identicalCount > 0 {
            skipIdentical.title = identicalCount == 1
                ? String(localized: "Skip 1 file with the same date and size")
                : String(localized: "Skip \(identicalCount) files with the same date and size")
            skipIdentical.target = self
            skipIdentical.action = #selector(refresh)
            skipIdentical.font = .systemFont(ofSize: 12.5)
            dialog.setFooterAccessory(skipIdentical)
        }
        continueButton = dialog.addButton(String(localized: "Continue"), response: .OK, isDefault: true)
        dialog.addButton(String(localized: "Cancel"), response: .cancel, isCancel: true)
        refresh()
    }

    /// One choice per conflict, or nil if cancelled.
    func run() -> [TransferPlanner.FileChoice]? {
        guard dialog.runModal() == .OK else { return nil }
        return rows.map { row in
            if skipIdentical.state == .on, row.identical { return .skip }
            switch (row.keepSource, row.keepDestination) {
            case (true, true): return .keepBoth
            case (true, false): return .replace
            default: return .skip
            }
        }
    }

    private func isDecided(_ row: Row) -> Bool {
        (skipIdentical.state == .on && row.identical) || row.keepSource || row.keepDestination
    }

    @objc private func refresh() {
        continueButton.isEnabled = rows.allSatisfy(isDecided)
        func state(_ values: [Bool]) -> NSControl.StateValue {
            values.allSatisfy { $0 } ? .on : (values.contains(true) ? .mixed : .off)
        }
        allSource.state = state(rows.map(\.keepSource))
        allDestination.state = state(rows.map(\.keepDestination))
        table.reloadData()
    }

    @objc private func toggleAll(_ sender: NSButton) {
        let on = sender.state != .off
        sender.state = on ? .on : .off
        for index in rows.indices {
            if sender === allSource { rows[index].keepSource = on } else { rows[index].keepDestination = on }
        }
        refresh()
    }

    func numberOfRows(in tableView: NSTableView) -> Int { rows.count }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row index: Int) -> NSView? {
        let row = rows[index]
        let view = ConflictRowView(name: row.name, source: row.source, destination: row.destination,
                                   sourceTitle: allSource.title, destinationTitle: allDestination.title)
        let skipped = skipIdentical.state == .on && row.identical
        view.set(keepSource: row.keepSource, keepDestination: row.keepDestination, enabled: !skipped)
        view.onChange = { [weak self] keepSource, keepDestination in
            guard let self else { return }
            self.rows[index].keepSource = keepSource
            self.rows[index].keepDestination = keepDestination
            self.refresh()
        }
        return view
    }
}

/// One clash in the File Conflict list: the name, then each version (check box, icon, date, size).
final class ConflictRowView: NSView {
    var onChange: ((Bool, Bool) -> Void)?
    private let sourceBox = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let destinationBox = NSButton(checkboxWithTitle: "", target: nil, action: nil)

    init(name: String, source: FileConflictDialog.Side, destination: FileConflictDialog.Side, sourceTitle: String, destinationTitle: String) {
        super.init(frame: .zero)
        let title = NSTextField.label(name, size: 13, weight: .semibold)
        title.lineBreakMode = .byTruncatingMiddle
        title.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let left = Self.side(source, box: sourceBox, newer: Self.isNewer(source, than: destination), larger: Self.isLarger(source, than: destination))
        let right = Self.side(destination, box: destinationBox, newer: Self.isNewer(destination, than: source), larger: Self.isLarger(destination, than: source))
        let separator = NSBox()
        separator.boxType = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false
        for box in [sourceBox, destinationBox] {
            box.target = self
            box.action = #selector(changed)
            box.imagePosition = .imageOnly
        }
        // VoiceOver reads "Files from Downloads, report.txt" — the column, then the file.
        sourceBox.setAccessibilityLabel("\(sourceTitle), \(name)")
        destinationBox.setAccessibilityLabel("\(destinationTitle), \(name)")
        [title, left, right, separator].forEach(addSubview)
        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            title.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            title.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -10),
            left.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            left.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            left.trailingAnchor.constraint(lessThanOrEqualTo: centerXAnchor, constant: -8),
            right.topAnchor.constraint(equalTo: left.topAnchor),
            right.leadingAnchor.constraint(equalTo: centerXAnchor, constant: 8),
            right.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -8),
            separator.leadingAnchor.constraint(equalTo: leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: trailingAnchor),
            separator.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func set(keepSource: Bool, keepDestination: Bool, enabled: Bool) {
        sourceBox.state = keepSource ? .on : .off
        destinationBox.state = keepDestination ? .on : .off
        sourceBox.isEnabled = enabled
        destinationBox.isEnabled = enabled
        alphaValue = enabled ? 1 : 0.5
    }

    @objc private func changed() {
        onChange?(sourceBox.state == .on, destinationBox.state == .on)
    }

    private static func isNewer(_ a: FileConflictDialog.Side, than b: FileConflictDialog.Side) -> Bool {
        guard let x = a.modified, let y = b.modified else { return false }
        return x.timeIntervalSince(y) > 2
    }

    private static func isLarger(_ a: FileConflictDialog.Side, than b: FileConflictDialog.Side) -> Bool {
        guard let x = a.size, let y = b.size else { return false }
        return x > y
    }

    /// Check box, file icon, and "Date modified" / "Size" lines (the newer date and larger size in bold).
    private static func side(_ side: FileConflictDialog.Side, box: NSButton, newer: Bool, larger: Bool) -> NSView {
        let icon = NSImageView(image: IconCache.icon(for: side.url))
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 40).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 40).isActive = true
        ThumbnailProvider.shared.requestThumbnail(for: side.url, size: 40, scale: NSScreen.main?.backingScaleFactor ?? 2) { [weak icon] image in
            icon?.image = image
        }
        let date = NSTextField.label(String(localized: "Date modified: \(Format.date(side.modified))"), size: 11.5, weight: newer ? .semibold : .regular, color: .secondaryLabelColor)
        let size = NSTextField.label(String(localized: "Size: \(side.size.map(Format.bytes) ?? "—")"), size: 11.5, weight: larger ? .semibold : .regular, color: .secondaryLabelColor)
        let lines = NSStackView(views: [date, size])
        lines.orientation = .vertical
        lines.alignment = .leading
        lines.spacing = 2
        let stack = NSStackView(views: [box, icon, lines])
        stack.alignment = .centerY
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }
}

// MARK: - Confirm Folder Replace

/// Explorer's "Confirm Folder Replace": merge the folders (asking later about clashing files), skip
/// this one, or cancel. "Do this for all current items" appears when more folders clash.
enum ConfirmFolderReplaceDialog {
    @MainActor
    static func ask(_ conflict: TransferPlanner.Conflict, source: URL, move: Bool) -> (TransferPlanner.FolderChoice, applyToAll: Bool) {
        let destination = conflict.destinationFolder.appendingPathComponent(conflict.name)
        let dialog = ExplorerDialog(title: String(localized: "Confirm Folder Replace"), width: 460)
        dialog.addRow(ExplorerDialog.label(String(localized: "This destination already contains a folder named “\(conflict.name)”"), size: 15), spacingAfter: 8)
        dialog.addRow(ExplorerDialog.label(String(localized: "If any files have the same names, you'll be asked whether you want to replace those files."), size: 12.5), spacingAfter: 8)
        dialog.addRow(ExplorerDialog.label(move ? String(localized: "Do you still want to move this folder?") : String(localized: "Do you still want to copy this folder?"), size: 12.5), spacingAfter: 12)
        for url in [source, destination] {
            let icon = NSImageView(image: IconCache.icon(for: url))
            icon.translatesAutoresizingMaskIntoConstraints = false
            icon.widthAnchor.constraint(equalToConstant: 32).isActive = true
            icon.heightAnchor.constraint(equalToConstant: 32).isActive = true
            let created = (try? url.resourceValues(forKeys: [.creationDateKey]))?.creationDate
            let lines = NSStackView(views: [
                NSTextField.label(url.lastPathComponent, size: 12.5, weight: .semibold),
                NSTextField.label(String(localized: "Date created: \(Format.date(created))"), size: 11.5, color: .secondaryLabelColor),
            ])
            lines.orientation = .vertical
            lines.alignment = .leading
            lines.spacing = 1
            let row = NSStackView(views: [icon, lines])
            row.spacing = 10
            dialog.addRow(row, spacingAfter: 8)
        }
        let applyAll = NSButton(checkboxWithTitle: String(localized: "Do this for all current items"), target: nil, action: nil)
        applyAll.font = .systemFont(ofSize: 12.5)
        if conflict.remaining > 1 { dialog.setFooterAccessory(applyAll) }
        dialog.addButton(String(localized: "Yes"), response: .OK, isDefault: true)
        dialog.addButton(String(localized: "No"), response: .abort)
        dialog.addButton(String(localized: "Cancel"), response: .cancel, isCancel: true)
        let response = dialog.runModal()
        let all = conflict.remaining > 1 && applyAll.state == .on
        switch response {
        case .OK: return (.merge, all)
        case .abort: return (.skip, all)
        default: return (.cancel, false)
        }
    }
}
