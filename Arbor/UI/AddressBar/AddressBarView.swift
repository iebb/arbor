import AppKit

protocol AddressBarDelegate: AnyObject {
    func addressBarGoBack()
    func addressBarGoForward()
    func addressBarGoUp()
    func addressBarRefresh()
    func addressBarNavigate(to location: Location)
    /// Returns false to keep the address in edit mode (e.g. the path wasn't found).
    func addressBarSubmit(path: String) -> Bool
    func addressBarSearch(_ query: String)
    func addressBarDidFinishEditing()
    func addressBarHistoryMenu(back: Bool) -> NSMenu?
    func addressBarSubfolderMenu(for location: Location) -> NSMenu
}

/// One clickable step in the breadcrumb trail.
struct BreadcrumbSegment {
    let title: String
    let location: Location
}

enum Breadcrumbs {
    static func segments(for location: Location) -> [BreadcrumbSegment] {
        switch location {
        case .thisMac:
            return [BreadcrumbSegment(title: String(localized: "This Mac"), location: .thisMac)]
        case .folder(let url):
            return folderSegments(url)
        case .search(let root, _):
            return folderSegments(root) + [BreadcrumbSegment(title: String(localized: "Search Results in \(Location.displayName(of: root))"), location: location)]
        case .archive(let url, let innerPath):
            var segs = folderSegments(url.parentFolder)
            segs.append(BreadcrumbSegment(title: url.lastPathComponent, location: .archive(url: url, innerPath: "")))
            var running = ""
            for part in innerPath.split(separator: "/").map(String.init) where !part.isEmpty {
                running = running.isEmpty ? part : "\(running)/\(part)"
                segs.append(BreadcrumbSegment(title: part, location: .archive(url: url, innerPath: running)))
            }
            return segs
        }
    }

    private static func folderSegments(_ url: URL) -> [BreadcrumbSegment] {
        var result = [BreadcrumbSegment(title: String(localized: "This Mac"), location: .thisMac)]
        let volumes = VolumeService.mountedVolumes()
        let volumeURL = VolumeService.volume(containing: url, in: volumes)?.url ?? URL(fileURLWithPath: "/", isDirectory: true)
        result.append(BreadcrumbSegment(title: Location.displayName(of: volumeURL), location: .folder(volumeURL)))
        #if DEBUG
        if DemoRedactor.enabled, let demoRoot = DemoRedactor.demoRoot,
           url.isSameItem(as: demoRoot) || url.isDescendant(of: demoRoot) {
            result.append(BreadcrumbSegment(title: FileManager.default.displayName(atPath: "/Users"), location: .folder(volumeURL)))
            result.append(BreadcrumbSegment(title: "Alex", location: .home))
            result.append(BreadcrumbSegment(title: demoRoot.lastPathComponent, location: .folder(demoRoot)))
            for folder in url.folderChain(below: demoRoot) {
                result.append(BreadcrumbSegment(title: Location.displayName(of: folder), location: .folder(folder)))
            }
            return result
        }
        #endif
        for folder in url.folderChain(below: volumeURL) {
            result.append(BreadcrumbSegment(title: Location.displayName(of: folder), location: .folder(folder)))
        }
        return result
    }

    static func icon(for location: Location) -> NSImage? {
        switch location {
        case .thisMac: return NSImage(named: NSImage.computerName)
        case .folder(let url): return IconCache.icon(for: url)
        case .search: return NSImage.symbol("magnifyingglass", size: 13)
        case .archive: return NSImage.symbol("doc.zipper", size: 13)
        }
    }
}

/// Explorer's address row: ← → ↑ ⟳, a breadcrumb address box you can click to type in, and a search box.
final class AddressBarView: NSView, NSTextFieldDelegate {
    weak var delegate: AddressBarDelegate?

    let backButton = HoverButton(symbol: "arrow.backward", toolTip: String(localized: "Back (⌥←)"), target: nil, action: nil)
    let forwardButton = HoverButton(symbol: "arrow.forward", toolTip: String(localized: "Forward (⌥→)"), target: nil, action: nil)
    let upButton = HoverButton(symbol: "arrow.up", toolTip: String(localized: "Up to parent folder (⌥↑)"), target: nil, action: nil)
    let refreshButton = HoverButton(symbol: "arrow.clockwise", toolTip: String(localized: "Refresh (F5)"), target: nil, action: nil)
    let addressBox = AddressBoxView()
    let breadcrumbs = BreadcrumbView()
    let pathField = NSTextField()
    let searchBox = SearchBoxView()
    var searchField: NSTextField { searchBox.textField }

    private var location: Location = .thisMac
    private var cancelRequested = false
    private var lastTypedLength = 0
    private var searchDebounce: DispatchWorkItem?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUp()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setUp() {
        for (button, action) in [(backButton, #selector(back)), (forwardButton, #selector(forward)), (upButton, #selector(up)), (refreshButton, #selector(refresh))] {
            button.target = self
            button.action = action
            // The system decides how wide these want to be, and that differs between macOS versions. In a
            // narrow bar they shrink to their minimum before the address and search boxes do.
            button.setContentCompressionResistancePriority(NSLayoutConstraint.Priority(465), for: .horizontal)
        }

        addressBox.translatesAutoresizingMaskIntoConstraints = false
        addressBox.onClick = { [weak self] in self?.beginEditing() }

        breadcrumbs.translatesAutoresizingMaskIntoConstraints = false
        breadcrumbs.onNavigate = { [weak self] location in self?.delegate?.addressBarNavigate(to: location) }
        breadcrumbs.menuProvider = { [weak self] location in self?.delegate?.addressBarSubfolderMenu(for: location) ?? NSMenu() }
        breadcrumbs.onClickEmpty = { [weak self] in self?.beginEditing() }

        pathField.translatesAutoresizingMaskIntoConstraints = false
        pathField.isBordered = false
        pathField.drawsBackground = false
        pathField.focusRingType = .none
        pathField.font = .systemFont(ofSize: 13)
        pathField.usesSingleLineMode = true
        pathField.cell?.isScrollable = true
        pathField.cell?.wraps = false
        pathField.lineBreakMode = .byClipping
        pathField.delegate = self
        pathField.isHidden = true

        addressBox.addSubview(breadcrumbs)
        addressBox.addSubview(pathField)

        searchBox.translatesAutoresizingMaskIntoConstraints = false
        searchBox.placeholderString = String(localized: "Search")
        searchBox.textField.delegate = self
        searchBox.onClear = { [weak self] in
            guard let self else { return }
            self.searchDebounce?.cancel()
            self.delegate?.addressBarSearch("")
        }

        [backButton, forwardButton, upButton, refreshButton, addressBox, searchBox].forEach(addSubview)

        // The search box takes 22% of the bar but gives way in a narrow window (or half of Dual Pane), so
        // the bar never keeps the window from shrinking. These stay below the priority of a window resize.
        let searchShare = searchBox.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.22)
        searchShare.priority = NSLayoutConstraint.Priority(470)
        let searchComfort = searchBox.widthAnchor.constraint(greaterThanOrEqualToConstant: 168)
        searchComfort.priority = NSLayoutConstraint.Priority(475)
        let addressComfort = addressBox.widthAnchor.constraint(greaterThanOrEqualToConstant: 200)
        addressComfort.priority = NSLayoutConstraint.Priority(480)

        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            backButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            forwardButton.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 2),
            forwardButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            upButton.leadingAnchor.constraint(equalTo: forwardButton.trailingAnchor, constant: 2),
            upButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            refreshButton.leadingAnchor.constraint(equalTo: upButton.trailingAnchor, constant: 2),
            refreshButton.centerYAnchor.constraint(equalTo: centerYAnchor),

            addressBox.leadingAnchor.constraint(equalTo: refreshButton.trailingAnchor, constant: 8),
            addressBox.centerYAnchor.constraint(equalTo: centerYAnchor),
            addressBox.heightAnchor.constraint(equalToConstant: ArborMetrics.barHeight),

            breadcrumbs.leadingAnchor.constraint(equalTo: addressBox.leadingAnchor, constant: 4),
            breadcrumbs.trailingAnchor.constraint(equalTo: addressBox.trailingAnchor, constant: -4),
            breadcrumbs.topAnchor.constraint(equalTo: addressBox.topAnchor),
            breadcrumbs.bottomAnchor.constraint(equalTo: addressBox.bottomAnchor),

            pathField.leadingAnchor.constraint(equalTo: addressBox.leadingAnchor, constant: 10),
            pathField.trailingAnchor.constraint(equalTo: addressBox.trailingAnchor, constant: -10),
            pathField.centerYAnchor.constraint(equalTo: addressBox.centerYAnchor),

            searchBox.leadingAnchor.constraint(equalTo: addressBox.trailingAnchor, constant: 8),
            searchBox.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            searchBox.centerYAnchor.constraint(equalTo: centerYAnchor),
            searchBox.heightAnchor.constraint(equalToConstant: ArborMetrics.barHeight),
            searchShare, searchComfort, addressComfort,
            searchBox.widthAnchor.constraint(greaterThanOrEqualToConstant: 76),
            addressBox.widthAnchor.constraint(greaterThanOrEqualToConstant: 84),
        ])
    }

    func display(location: Location, canGoBack: Bool, canGoForward: Bool, canGoUp: Bool) {
        self.location = location
        backButton.isEnabled = canGoBack
        forwardButton.isEnabled = canGoForward
        upButton.isEnabled = canGoUp
        backButton.menu = delegate?.addressBarHistoryMenu(back: true)
        forwardButton.menu = delegate?.addressBarHistoryMenu(back: false)
        breadcrumbs.set(Breadcrumbs.segments(for: location), icon: Breadcrumbs.icon(for: location))
        let scope = location.scopeURL.map { Location.displayName(of: $0) } ?? String(localized: "This Mac")
        searchBox.placeholderString = String(localized: "Search \(scope)")
        if case .search(_, let query) = location {
            if searchField.stringValue != query { searchBox.stringValue = query }
        } else {
            searchDebounce?.cancel()
            searchBox.stringValue = ""
            if let editor = searchField.currentEditor(), window?.firstResponder === editor {
                window?.makeFirstResponder(nil)
            }
        }
        searchBox.isEnabled = location.scopeURL != nil
        if isEditingPath { endEditing() }
    }

    // MARK: Path editing

    var isEditingPath: Bool { !pathField.isHidden }

    func beginEditing() {
        completionCache = nil
        pathField.stringValue = location.editablePath
        lastTypedLength = (pathField.stringValue as NSString).length
        pathField.isHidden = false
        breadcrumbs.isHidden = true
        addressBox.isEditing = true
        window?.makeFirstResponder(pathField)
        pathField.currentEditor()?.selectAll(nil)
    }

    private func endEditing() {
        pathField.isHidden = true
        breadcrumbs.isHidden = false
        addressBox.isEditing = false
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        if control === pathField, selector == #selector(NSResponder.cancelOperation(_:)) {
            cancelRequested = true
            window?.makeFirstResponder(nil)
            return true
        }
        if control === searchField {
            if selector == #selector(NSResponder.insertNewline(_:)) {
                searchDebounce?.cancel()
                delegate?.addressBarSearch(searchField.stringValue)
                return true
            }
            if selector == #selector(NSResponder.cancelOperation(_:)) {
                searchDebounce?.cancel()
                if !searchField.stringValue.isEmpty {
                    searchBox.stringValue = ""
                    delegate?.addressBarSearch("")
                }
                window?.makeFirstResponder(nil)
                delegate?.addressBarDidFinishEditing()
                return true
            }
        }
        return false
    }

    func controlTextDidBeginEditing(_ notification: Notification) {
        if (notification.object as? NSTextField) === searchField {
            searchBox.isFocused = true
        }
    }

    func controlTextDidEndEditing(_ notification: Notification) {
        if (notification.object as? NSTextField) === searchField {
            searchBox.isFocused = false
            return
        }
        guard (notification.object as? NSTextField) === pathField else { return }
        let movement = notification.userInfo?["NSTextMovement"] as? Int ?? 0
        let cancelled = cancelRequested
        cancelRequested = false
        if !cancelled, movement == NSTextMovement.return.rawValue {
            let text = pathField.stringValue
            endEditing()
            if delegate?.addressBarSubmit(path: text) == false {
                DispatchQueue.main.async { [weak self] in
                    guard let self else { return }
                    self.beginEditing()
                    self.pathField.stringValue = text
                }
            }
            return
        }
        endEditing()
        if cancelled { delegate?.addressBarDidFinishEditing() }
    }

    /// Inline autocomplete of folder names as you type a path, and debounced search as you type in search.
    func controlTextDidChange(_ notification: Notification) {
        if (notification.object as? NSTextField) === searchField {
            searchBox.updateClearVisibility()
            scheduleSearch()
            return
        }
        guard (notification.object as? NSTextField) === pathField,
              let editor = pathField.currentEditor() as? NSTextView else { return }
        let length = (editor.string as NSString).length
        lastChangeGrew = length > lastTypedLength
        lastTypedLength = length
        completeTypedPath(in: editor)
    }

    /// Whether the last edit of the path added text (completion is offered only then, not after Delete).
    private var lastChangeGrew = false

    /// Fills in the rest of the first folder name that starts with what's typed, selected so typing on
    /// replaces it. The folder is listed in the background the first time (a share that stopped
    /// answering must not hang typing), and the completion appears when the list arrives.
    private func completeTypedPath(in editor: NSTextView) {
        let text = editor.string
        let length = (text as NSString).length
        guard lastChangeGrew, editor.selectedRange() == NSRange(location: length, length: 0) else { return }
        let expanded = (text as NSString).expandingTildeInPath
        guard let slash = expanded.lastIndex(of: "/") else { return }
        let directory = String(expanded[...slash])
        let prefix = String(expanded[expanded.index(after: slash)...])
        guard !prefix.isEmpty else { return }
        guard let cache = completionCache, cache.directory == directory else {
            guard completionLoading != directory else { return }
            completionLoading = directory
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                let names = Self.subfolderNames(in: directory)
                DispatchQueue.main.async {
                    guard let self, self.completionLoading == directory else { return }
                    self.completionLoading = nil
                    self.completionCache = (directory, names)
                    if let editor = self.pathField.currentEditor() as? NSTextView { self.completeTypedPath(in: editor) }
                }
            }
            return
        }
        let lowered = prefix.lowercased()
        guard let match = cache.names.first(where: {
            (!$0.hasPrefix(".") || prefix.hasPrefix(".")) && $0.lowercased().hasPrefix(lowered)
        }) else { return }
        let remainder = String(match.dropFirst(prefix.count))
        guard !remainder.isEmpty else { return }
        editor.replaceCharacters(in: NSRange(location: length, length: 0), with: remainder)
        editor.setSelectedRange(NSRange(location: length, length: (remainder as NSString).length))
    }

    /// The folder names in a directory, sorted, read once per folder while typing rather than on
    /// every keystroke.
    private var completionCache: (directory: String, names: [String])?
    /// The directory being listed in the background.
    private var completionLoading: String?

    /// Entry types come from the directory itself; only links are looked up.
    private static func subfolderNames(in directory: String) -> [String] {
        var names: [String] = []
        if let dir = opendir(directory) {
            defer { closedir(dir) }
            while let entry = readdir(dir) {
                let name = withUnsafeBytes(of: entry.pointee.d_name) { raw in
                    String(decoding: raw.prefix(Int(entry.pointee.d_namlen)), as: UTF8.self)
                }
                if name == "." || name == ".." { continue }
                let type = entry.pointee.d_type
                if type == DT_DIR {
                    names.append(name)
                } else if type == DT_LNK || type == DT_UNKNOWN {
                    var isDir: ObjCBool = false
                    if FileManager.default.fileExists(atPath: directory + name, isDirectory: &isDir), isDir.boolValue { names.append(name) }
                }
            }
        }
        names.sort { $0.localizedStandardCompare($1) == .orderedAscending }
        return names
    }

    // MARK: Buttons and search

    @objc private func back() { delegate?.addressBarGoBack() }
    @objc private func forward() { delegate?.addressBarGoForward() }
    @objc private func up() { delegate?.addressBarGoUp() }
    @objc private func refresh() { delegate?.addressBarRefresh() }

    private func scheduleSearch() {
        searchDebounce?.cancel()
        let query = searchField.stringValue
        let work = DispatchWorkItem { [weak self] in
            self?.delegate?.addressBarSearch(query)
        }
        searchDebounce = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22, execute: work)
    }

    func focusSearch() {
        guard searchBox.isEnabled else { return }
        searchBox.isFocused = true
        window?.makeFirstResponder(searchField)
    }
}

/// The crisp address box. Clicking empty space in it switches to typing.
final class AddressBoxView: NSView {
    var onClick: (() -> Void)?
    var isEditing = false { didSet { needsDisplay = true } }

    override var wantsUpdateLayer: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = ArborMetrics.controlCornerRadius
        layer?.cornerCurve = .continuous
        layer?.borderWidth = 1
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func updateLayer() {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            layer?.cornerRadius = ArborMetrics.controlCornerRadius
            layer?.cornerCurve = .continuous
            layer?.masksToBounds = true
            layer?.backgroundColor = NSColor.textBackgroundColor.cgColor
            let idleBorder = isDark ? NSColor(white: 1, alpha: 0.14) : NSColor(white: 0, alpha: 0.16)
            layer?.borderColor = (isEditing ? NSColor.controlAccentColor : idleBorder).cgColor
            layer?.borderWidth = isEditing ? 1.5 : 1
        }
    }

    override func mouseDown(with event: NSEvent) {
        onClick?()
    }
}

/// Crisp search box styled identically to AddressBoxView (avoids macOS 26 capsule pill NSSearchField).
final class SearchBoxView: NSView {
    let textField = NSTextField()
    var onClear: (() -> Void)?

    private let iconView = NSImageView()
    private let clearButton = NSButton()

    var isFocused = false { didSet { needsDisplay = true } }

    var isEnabled: Bool = true {
        didSet {
            textField.isEnabled = isEnabled
            alphaValue = isEnabled ? 1.0 : 0.55
            updateClearVisibility()
        }
    }

    var placeholderString: String? {
        get { textField.placeholderString }
        set { textField.placeholderString = newValue }
    }

    var stringValue: String {
        get { textField.stringValue }
        set {
            textField.stringValue = newValue
            updateClearVisibility()
        }
    }

    override var wantsUpdateLayer: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true

        iconView.image = NSImage.symbol("magnifyingglass", size: 12, weight: .medium)
        iconView.contentTintColor = .secondaryLabelColor
        iconView.imageScaling = .scaleProportionallyDown
        iconView.translatesAutoresizingMaskIntoConstraints = false

        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.isBordered = false
        textField.drawsBackground = false
        textField.focusRingType = .none
        textField.font = .systemFont(ofSize: 12.5)
        textField.usesSingleLineMode = true
        textField.cell?.isScrollable = true
        textField.cell?.wraps = false
        textField.lineBreakMode = .byClipping
        textField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        textField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        clearButton.image = NSImage.symbol("xmark.circle.fill", size: 12)
        clearButton.contentTintColor = .tertiaryLabelColor
        clearButton.isBordered = false
        clearButton.setButtonType(.momentaryChange)
        clearButton.target = self
        clearButton.action = #selector(clearClicked)
        clearButton.isHidden = true
        clearButton.translatesAutoresizingMaskIntoConstraints = false

        [iconView, textField, clearButton].forEach(addSubview)
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 14),
            iconView.heightAnchor.constraint(equalToConstant: 14),

            textField.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 6),
            textField.trailingAnchor.constraint(equalTo: clearButton.leadingAnchor, constant: -4),
            textField.centerYAnchor.constraint(equalTo: centerYAnchor),

            clearButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            clearButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            clearButton.widthAnchor.constraint(equalToConstant: 16),
            clearButton.heightAnchor.constraint(equalToConstant: 16),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func updateClearVisibility() {
        clearButton.isHidden = !isEnabled || textField.stringValue.isEmpty
    }

    override func updateLayer() {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            layer?.cornerRadius = ArborMetrics.controlCornerRadius
            layer?.cornerCurve = .continuous
            layer?.masksToBounds = true
            layer?.backgroundColor = NSColor.textBackgroundColor.cgColor
            let idleBorder = isDark ? NSColor(white: 1, alpha: 0.14) : NSColor(white: 0, alpha: 0.16)
            layer?.borderColor = (isFocused ? NSColor.controlAccentColor : idleBorder).cgColor
            layer?.borderWidth = isFocused ? 1.5 : 1
        }
    }

    override func mouseDown(with event: NSEvent) {
        guard isEnabled else { return }
        isFocused = true
        window?.makeFirstResponder(textField)
    }

    @objc private func clearClicked() {
        stringValue = ""
        onClear?()
    }
}

/// Breadcrumb trail: "This Mac › Macintosh HD › Users › you", each with a › menu of subfolders.
/// When space runs out, the leading segments collapse into a « menu, like Explorer.
final class BreadcrumbView: NSView {
    var onNavigate: ((Location) -> Void)?
    var menuProvider: ((Location) -> NSMenu)?
    var onClickEmpty: (() -> Void)?

    private var segments: [BreadcrumbSegment] = []
    private var segmentButtons: [NSButton] = []
    private var chevronButtons: [NSButton] = []
    private let iconView = NSImageView()
    private let overflowButton = NSButton()

    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        iconView.imageScaling = .scaleProportionallyUpOrDown
        addSubview(iconView)
        overflowButton.image = NSImage.symbol("chevron.backward.2", size: 9, weight: .semibold)
        overflowButton.bezelStyle = .recessed
        overflowButton.showsBorderOnlyWhileMouseInside = true
        overflowButton.target = self
        overflowButton.action = #selector(showOverflow(_:))
        overflowButton.toolTip = String(localized: "Previous locations")
        addSubview(overflowButton)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func set(_ newSegments: [BreadcrumbSegment], icon: NSImage?) {
        segmentButtons.forEach { $0.removeFromSuperview() }
        chevronButtons.forEach { $0.removeFromSuperview() }
        segments = newSegments
        iconView.image = icon
        segmentButtons = newSegments.enumerated().map { index, segment in
            let button = NSButton(title: segment.title, target: self, action: #selector(segmentClicked(_:)))
            button.bezelStyle = .recessed
            button.showsBorderOnlyWhileMouseInside = true
            let isLast = index == newSegments.count - 1
            button.font = .systemFont(ofSize: 12.5, weight: isLast ? .medium : .regular)
            button.tag = index
            button.lineBreakMode = .byTruncatingMiddle
            addSubview(button)
            return button
        }
        chevronButtons = newSegments.enumerated().map { index, _ in
            let button = NSButton(image: NSImage.symbol("chevron.forward", size: 9, weight: .semibold) ?? NSImage(), target: self, action: #selector(chevronClicked(_:)))
            button.bezelStyle = .recessed
            button.showsBorderOnlyWhileMouseInside = true
            button.tag = index
            button.toolTip = String(localized: "Show folders")
            button.setAccessibilityLabel(String(localized: "Show folders"))
            addSubview(button)
            return button
        }
        needsLayout = true
    }

    override func layout() {
        super.layout()
        let height = bounds.height
        let buttonHeight: CGFloat = 22
        let y = (height - buttonHeight) / 2
        iconView.frame = NSRect(x: 6, y: (height - 16) / 2, width: 16, height: 16)
        var x: CGFloat = 26

        let widths = segmentButtons.map { min($0.fittingSize.width, 260) }
        let chevronWidth: CGFloat = 16
        let overflowWidth: CGFloat = 24
        let available = bounds.width - x - 4
        var first = 0
        func total(from start: Int) -> CGFloat {
            (start..<segments.count).reduce(0) { $0 + widths[$1] + chevronWidth }
        }
        while first < segments.count - 1, total(from: first) + (first > 0 ? overflowWidth : 0) > available {
            first += 1
        }

        overflowButton.isHidden = first == 0
        if first > 0 {
            overflowButton.frame = NSRect(x: x, y: y, width: overflowWidth - 2, height: buttonHeight)
            x += overflowWidth
        }
        for index in segments.indices {
            let visible = index >= first
            segmentButtons[index].isHidden = !visible
            chevronButtons[index].isHidden = !visible
            guard visible else { continue }
            let width = min(widths[index], max(40, bounds.width - x - chevronWidth - 4))
            segmentButtons[index].frame = NSRect(x: x, y: y, width: width, height: buttonHeight)
            x += width
            chevronButtons[index].frame = NSRect(x: x, y: y, width: chevronWidth, height: buttonHeight)
            x += chevronWidth
        }
        overflowButton.tag = first
        // Laid out left to right above; flipped for right-to-left languages.
        if userInterfaceLayoutDirection == .rightToLeft {
            for view in subviews { view.frame.origin.x = bounds.width - view.frame.maxX }
        }
    }

    override func mouseDown(with event: NSEvent) {
        onClickEmpty?()
    }

    @objc private func segmentClicked(_ sender: NSButton) {
        guard segments.indices.contains(sender.tag) else { return }
        onNavigate?(segments[sender.tag].location)
    }

    @objc private func chevronClicked(_ sender: NSButton) {
        guard segments.indices.contains(sender.tag), let menu = menuProvider?(segments[sender.tag].location) else { return }
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.maxY + 4), in: sender)
    }

    @objc private func showOverflow(_ sender: NSButton) {
        let menu = NSMenu()
        for index in (0..<sender.tag).reversed() {
            let segment = segments[index]
            let item = NSMenuItem(title: segment.title, action: #selector(overflowItemChosen(_:)), keyEquivalent: "")
            item.target = self
            item.tag = index
            item.image = Breadcrumbs.icon(for: segment.location)?.menuSized
            menu.addItem(item)
        }
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.maxY + 4), in: sender)
    }

    @objc private func overflowItemChosen(_ sender: NSMenuItem) {
        onNavigate?(segments[sender.tag].location)
    }
}
