import AppKit
import UniformTypeIdentifiers

/// Windows' "How do you want to open this?": every installed app, grouped into Pinned, Suggested and
/// Other apps. Opening an app pins it for the selection's types. Each row can be pinned or unpinned and
/// hidden from or shown in Open with. For files of one type it can also set or remove the macOS default.
final class OpenWithPickerWindowController: NSWindowController, NSWindowDelegate, NSTableViewDataSource, NSTableViewDelegate, NSSearchFieldDelegate {
    private enum Row {
        case header(String)
        case app(URL)
    }

    /// An app with its name and path key worked out once, so searching never asks the disk.
    private struct AppEntry {
        let url: URL
        let key: String
        let name: String

        init(_ url: URL) {
            self.url = url
            key = url.pathKey
            name = OpenWithService.displayName(of: url)
        }
    }

    private static var open: [OpenWithPickerWindowController] = []
    /// Every installed app, sorted by name (other copies of Arbor left out). Kept between pickers and
    /// re-read in the background each time one opens, so opening never waits on a disk scan.
    private static var installedCache: [AppEntry]?

    /// Shows the picker as a sheet on `parent` (or as its own window) for `urls`. `isFolder` answers from
    /// what the caller already knows, so a big selection isn't checked on disk item by item.
    static func present(for urls: [URL], over parent: NSWindow?, isFolder: (URL) -> Bool = OpenWithService.isFolder, completion: (() -> Void)? = nil) {
        guard !urls.isEmpty else { return }
        let controller = OpenWithPickerWindowController(urls: urls, isFolder: isFolder)
        controller.completion = completion
        open.append(controller)
        if let parent, parent.attachedSheet == nil, let sheet = controller.window {
            parent.beginSheet(sheet)
        } else {
            controller.showWindow(nil)
            controller.window?.center()
            controller.window?.makeKeyAndOrderFront(nil)
        }
    }

    private let urls: [URL]
    private let keys: [String]
    private let fileType: UTType?
    private var completion: (() -> Void)?
    private var extraApps: [AppEntry] = [] { didSet { rebuildOtherApps() } }
    private var installed: [AppEntry] = OpenWithPickerWindowController.installedCache ?? [] { didSet { rebuildOtherApps() } }
    /// `extraApps` and `installed` in name order, sorted only when one of them changes.
    private var otherApps: [AppEntry] = []
    private var rows: [Row] = []
    private let typeSamples: [URL]
    /// Asked once, not on every keystroke in the search field.
    private lazy var registered: [AppEntry] = OpenWithService.sortedByName(OpenWithService.registeredApps(for: typeSamples)).map(AppEntry.init)
    /// The macOS default for `fileType`, read once per reload rather than once per row.
    private var currentDefaultKey: String?

    private let tableView = NSTableView()
    private let searchField = NSSearchField()
    private let alwaysBox = NSButton(checkboxWithTitle: "", target: nil, action: nil)
    private let removeDefaultButton = NSButton(title: String(localized: "Remove default"), target: nil, action: nil)
    private let defaultNote = NSTextField.label("", size: 11, color: .secondaryLabelColor)
    private let openButton = NSButton(title: String(localized: "Open"), target: nil, action: nil)

    private init(urls: [URL], isFolder: (URL) -> Bool) {
        self.urls = urls
        // One item per type is enough for every question below (see `representatives`).
        let samples = OpenWithService.representatives(for: urls, isFolder: isFolder).map(\.url)
        typeSamples = samples
        keys = OpenWithService.typeKeys(for: samples)
        fileType = OpenWithService.canChangeDefaults ? OpenWithService.commonFileType(for: samples) : nil
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 440, height: 560), styleMask: [.titled, .closable, .resizable], backing: .buffered, defer: false)
        panel.isReleasedWhenClosed = false
        panel.minSize = NSSize(width: 380, height: 420)
        super.init(window: panel)
        panel.delegate = self
        panel.title = String(localized: "Open with")
        build()
        rebuildOtherApps()
        reload(keepSelection: nil)
        loadInstalledApps()
    }

    private func loadInstalledApps() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let entries = OpenWithService.installedApps()
                .filter { !OpenWithService.isOtherCopyOfArbor($0) }
                .map(AppEntry.init)
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            DispatchQueue.main.async { [weak self] in
                Self.installedCache = entries
                guard let self else { return }
                self.installed = entries
                self.reload(keepSelection: self.selectedApp)
            }
        }
    }

    private func rebuildOtherApps() {
        otherApps = extraApps.isEmpty ? installed
            : (extraApps + installed).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: Layout

    private func build() {
        guard let window else { return }
        let heading = urls.count == 1
            ? String(localized: "How do you want to open “\(urls[0].lastPathComponent)”?")
            : String(localized: "How do you want to open these items?")
        let title = NSTextField.label(heading, size: 15, weight: .semibold)
        title.lineBreakMode = .byTruncatingMiddle

        searchField.placeholderString = String(localized: "Search apps")
        searchField.delegate = self
        searchField.translatesAutoresizingMaskIntoConstraints = false

        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("app"))
        column.resizingMask = .autoresizingMask
        tableView.addTableColumn(column)
        tableView.headerView = nil
        tableView.rowHeight = 30
        tableView.style = .inset
        tableView.dataSource = self
        tableView.delegate = self
        tableView.target = self
        tableView.doubleAction = #selector(openPressed)
        let scroll = NSScrollView()
        scroll.documentView = tableView
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder
        scroll.translatesAutoresizingMaskIntoConstraints = false

        let browse = NSButton(title: String(localized: "Look for another app on this Mac…"), target: self, action: #selector(browsePressed))
        browse.bezelStyle = .inline
        browse.translatesAutoresizingMaskIntoConstraints = false

        alwaysBox.target = self
        alwaysBox.action = #selector(selectionOrOptionChanged)
        removeDefaultButton.target = self
        removeDefaultButton.action = #selector(removeDefaultPressed)
        defaultNote.lineBreakMode = .byWordWrapping
        defaultNote.maximumNumberOfLines = 3
        defaultNote.preferredMaxLayoutWidth = 400
        let defaults = NSStackView(views: [alwaysBox, removeDefaultButton, defaultNote])
        defaults.orientation = .vertical
        defaults.alignment = .leading
        defaults.spacing = 6
        defaults.translatesAutoresizingMaskIntoConstraints = false
        defaults.isHidden = fileType == nil
        if let fileType {
            let ext = urls[0].pathExtension.isEmpty ? (fileType.localizedDescription ?? fileType.identifier) : urls[0].pathExtension.lowercased()
            alwaysBox.title = String(localized: "Always use this app to open .\(ext) files")
        }

        let cancel = NSButton(title: String(localized: "Cancel"), target: self, action: #selector(closeWindow))
        cancel.keyEquivalent = "\u{1b}"
        openButton.target = self
        openButton.action = #selector(openPressed)
        openButton.keyEquivalent = "\r"
        for button in [cancel, openButton] { button.widthAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true }
        let buttons = NSStackView(views: [cancel, openButton])
        buttons.spacing = 8
        buttons.translatesAutoresizingMaskIntoConstraints = false

        let content = WindowBackgroundView()
        [title, searchField, scroll, browse, defaults, buttons].forEach(content.addSubview)
        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: content.topAnchor, constant: 16),
            title.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 18),
            title.trailingAnchor.constraint(lessThanOrEqualTo: content.trailingAnchor, constant: -18),
            searchField.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 12),
            searchField.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 18),
            searchField.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -18),
            scroll.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 10),
            scroll.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 18),
            scroll.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -18),
            scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 220),
            browse.topAnchor.constraint(equalTo: scroll.bottomAnchor, constant: 8),
            browse.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 18),
            defaults.topAnchor.constraint(equalTo: browse.bottomAnchor, constant: 12),
            defaults.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 18),
            defaults.trailingAnchor.constraint(lessThanOrEqualTo: content.trailingAnchor, constant: -18),
            buttons.topAnchor.constraint(equalTo: defaults.bottomAnchor, constant: 14),
            buttons.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -18),
            buttons.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16),
            content.widthAnchor.constraint(greaterThanOrEqualToConstant: 380),
        ])
        window.contentView = content
        window.initialFirstResponder = searchField
    }

    // MARK: Rows

    private func reload(keepSelection selected: URL?) {
        let pins = OpenWithService.pins
        let query = searchField.stringValue.trimmingCharacters(in: .whitespaces)
        let own = Bundle.main.bundleURL.pathKey
        var seen: Set<String> = [own]
        func take(_ apps: [AppEntry]) -> [URL] {
            apps.filter { seen.insert($0.key).inserted && (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)) }.map(\.url)
        }

        let current = fileType.flatMap(OpenWithService.currentDefault(for:))
        currentDefaultKey = current?.pathKey
        let pinned = take(pins.common(.pinned, keys: keys).compactMap(OpenWithService.resolve)
            .filter { !OpenWithService.isOtherCopyOfArbor($0) }.map(AppEntry.init))
        var suggestedSource = registered.filter { !OpenWithService.isOtherCopyOfArbor($0.url) }
        if let current {
            suggestedSource.removeAll { $0.key == currentDefaultKey }
            suggestedSource.insert(AppEntry(current), at: 0)
        }
        let suggested = take(suggestedSource)
        let other = take(otherApps)

        rows = []
        for (title, apps) in [(String(localized: "Pinned"), pinned), (String(localized: "Suggested"), suggested), (String(localized: "Other apps"), other)] where !apps.isEmpty {
            rows.append(.header(title))
            rows += apps.map(Row.app)
        }
        tableView.reloadData()
        // Keep the app that was selected; if the search hid it, select the first match instead, so
        // Return never opens whichever app moved into the old row.
        let selectedKey = selected?.pathKey
        let keep = selectedKey.flatMap { key in rows.firstIndex { if case .app(let url) = $0 { return url.pathKey == key }; return false } }
        if let index = keep ?? rows.firstIndex(where: { if case .app = $0 { return true }; return false }) {
            tableView.selectRowIndexes([index], byExtendingSelection: false)
            // The group heading floats over the top row, so bring the row above into view as well (for the
            // first app that's its heading).
            tableView.scrollRowToVisible(index)
            tableView.scrollRowToVisible(index - 1)
        } else {
            tableView.deselectAll(nil)
        }
        selectionOrOptionChanged()
    }

    private var selectedApp: URL? {
        guard tableView.selectedRow >= 0, case .app(let url) = rows[tableView.selectedRow] else { return nil }
        return url
    }

    func numberOfRows(in tableView: NSTableView) -> Int { rows.count }

    func tableView(_ tableView: NSTableView, isGroupRow row: Int) -> Bool {
        if case .header = rows[row] { return true }
        return false
    }

    func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool {
        !self.tableView(tableView, isGroupRow: row)
    }

    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        switch rows[row] {
        case .header(let title):
            return NSTextField.label(title, size: 11, weight: .semibold, color: .secondaryLabelColor)
        case .app(let app):
            return appRow(app)
        }
    }

    private func appRow(_ app: URL) -> NSView {
        let remembered = RememberedApp(url: app)
        let pins = OpenWithService.pins
        let isPinned = pins.contains(.pinned, remembered, keys: keys)
        let isHidden = pins.contains(.hidden, remembered, keys: keys)

        let icon = NSImageView(image: NSWorkspace.shared.icon(forFile: app.path))
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 22).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 22).isActive = true
        var name = OpenWithService.displayName(of: app)
        if currentDefaultKey != nil, currentDefaultKey == app.pathKey {
            name = String(localized: "\(name) (default)")
        }
        let label = NSTextField.label(name, color: isHidden ? .secondaryLabelColor : .labelColor)
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let pin = PickerToggle(symbol: isPinned ? "pin.fill" : "pin", tip: isPinned ? String(localized: "Unpin") : String(localized: "Pin to the top of Open with")) { [weak self] in
            guard let self else { return }
            if isPinned { pins.remove(.pinned, remembered, keys: self.keys) } else { pins.add(.pinned, remembered, keys: self.keys) }
            self.reload(keepSelection: app)
        }
        let hide = PickerToggle(symbol: isHidden ? "eye.slash" : "eye", tip: isHidden ? String(localized: "Show in Open with") : String(localized: "Hide from Open with")) { [weak self] in
            guard let self else { return }
            if isHidden { pins.remove(.hidden, remembered, keys: self.keys) } else { pins.add(.hidden, remembered, keys: self.keys) }
            self.reload(keepSelection: app)
        }
        let spacer = NSView()
        spacer.setContentHuggingPriority(.init(1), for: .horizontal)
        let stack = NSStackView(views: [icon, label, spacer, pin, hide])
        stack.spacing = 8
        stack.edgeInsets = NSEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        return stack
    }

    // MARK: Actions

    func controlTextDidChange(_ obj: Notification) {
        reload(keepSelection: selectedApp)
    }

    func tableViewSelectionDidChange(_ notification: Notification) {
        selectionOrOptionChanged()
    }

    @objc private func selectionOrOptionChanged() {
        openButton.isEnabled = selectedApp != nil
        guard let fileType else { return }
        let original = OpenWithService.originalDefault(for: fileType)
        removeDefaultButton.isEnabled = original != nil
        defaultNote.stringValue = original.map { String(localized: "Removing the default switches back to \(OpenWithService.displayName(of: $0)).") }
            ?? String(localized: "macOS can't clear a default that wasn't set in Arbor. Choose another app instead.")
    }

    @objc private func browsePressed() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        panel.prompt = String(localized: "Choose")
        guard let window else { return }
        panel.beginSheetModal(for: window) { [weak self] response in
            guard let self, response == .OK, let app = panel.url else { return }
            self.extraApps.append(AppEntry(app))
            self.searchField.stringValue = ""
            self.reload(keepSelection: app)
        }
    }

    @objc private func removeDefaultPressed() {
        guard let fileType else { return }
        OpenWithService.removeDefault(for: fileType) { [weak self] error in
            guard let self else { return }
            if let error, !OpenWithService.isUserCancel(error) { FileOperationService.shared.present(error, window: self.window) }
            self.reload(keepSelection: self.selectedApp)
        }
    }

    @objc private func openPressed() {
        guard let app = selectedApp else { return }
        OpenWithService.pins.add(.pinned, RememberedApp(url: app), keys: keys)
        NSWorkspace.shared.open(urls, withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration())
        guard let fileType, alwaysBox.state == .on else { return closeWindow() }
        OpenWithService.setDefault(app, for: fileType) { [weak self] error in
            if let error, !OpenWithService.isUserCancel(error) { FileOperationService.shared.present(error, window: nil) }
            self?.closeWindow()
        }
    }

    @objc private func closeWindow() {
        guard let window else { return }
        if let parent = window.sheetParent { parent.endSheet(window) } else { window.close() }
        finish()
    }

    func windowWillClose(_ notification: Notification) { finish() }

    private func finish() {
        completion?()
        completion = nil
        Self.open.removeAll { $0 === self }
    }
}

/// A small borderless symbol button that runs a closure (the picker's pin and hide toggles).
private final class PickerToggle: NSButton {
    private let handler: () -> Void

    init(symbol: String, tip: String, handler: @escaping () -> Void) {
        self.handler = handler
        super.init(frame: .zero)
        image = NSImage.symbol(symbol)
        imagePosition = .imageOnly
        isBordered = false
        toolTip = tip
        setAccessibilityLabel(tip)
        target = self
        action = #selector(fire)
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 22).isActive = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func fire() { handler() }
}
