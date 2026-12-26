import AppKit
import UniformTypeIdentifiers

/// Explorer's "Folder Options" dialog: General, View and Search tabs with OK / Cancel / Apply.
///
/// Changes are made to a draft and only take effect on Apply or OK, like Windows. "Apply to Folders",
/// "Reset Folders" and "Clear" act straight away (they do in Explorer too).
final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    private var draft: [FolderOption: Bool] = [:]
    private var draftStart: StartLocation = .home
    private var draftLanguage: AppLanguage = .system
    private var draftHotKey: HotKeyChoice = .off
    private var draftLoginItem = false
    private var draftMenuStyle: ContextMenuStyle = .grouped
    private let menuStylePopup = NSPopUpButton()
    private let hotKeyPopup = NSPopUpButton()
    private let languagePopup = NSPopUpButton()
    private let loginBox = NSButton(checkboxWithTitle: String(localized: "Open Arbor at login"), target: nil, action: nil)
    private var refreshers: [() -> Void] = []
    private let startPopup = NSPopUpButton()
    private let applyButton = NSButton(title: String(localized: "Apply"), target: nil, action: nil)
    private let tabControl = ArborTabControl(titles: [
        String(localized: "General"),
        String(localized: "View"),
        String(localized: "Search"),
    ])
    private let tabView = NSTabView()
    private var contentHeight: NSLayoutConstraint!
    private let defaultStatus = NSTextField.label("", size: 11, color: .secondaryLabelColor)
    private let revealStatus = NSTextField.label("", size: 11, color: .secondaryLabelColor)

    init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 600),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = String(localized: "Folder Options")
        window.isReleasedWhenClosed = false
        super.init(window: window)
        window.delegate = self
        build()
        window.center()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    /// Shows the dialog with the current settings (discarding any edits left from last time).
    func present() {
        loadDraft()
        fitHeight()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }

    func selectTab(at index: Int) {
        guard index >= 0, index < tabView.numberOfTabViewItems else { return }
        tabControl.select(index: index, notify: false)
        tabView.selectTabViewItem(at: index)
        fitHeight()
    }

    /// Makes the dialog as tall as the current page needs, but never taller than the screen: a page that
    /// doesn't fit scrolls, so OK, Cancel and Apply are always in reach.
    private func fitHeight() {
        guard let window, let page = tabView.selectedTabViewItem?.view as? NSScrollView, let document = page.documentView else { return }
        window.contentView?.layoutSubtreeIfNeeded()
        let chrome = contentHeight.constant - page.frame.height
        let titleBar = window.frame.height - window.contentRect(forFrameRect: window.frame).height
        let screen = (window.screen ?? NSScreen.main)?.visibleFrame
        contentHeight.constant = Self.contentHeight(page: ceil(document.fittingSize.height), chrome: chrome, available: (screen?.height ?? .infinity) - titleBar)
        var frame = window.frame
        frame.size.height = contentHeight.constant + titleBar
        frame.origin.y = window.frame.maxY - frame.height
        if let screen { frame.origin.y = max(frame.origin.y, screen.minY) }
        window.setFrame(frame, display: true)
    }

    /// `chrome` is everything around the page: the tabs, the buttons and the margins.
    static func contentHeight(page: CGFloat, chrome: CGFloat, available: CGFloat) -> CGFloat {
        min(max(page + chrome, 360), available)
    }

    private func loadDraft() {
        draft = Dictionary(uniqueKeysWithValues: FolderOption.allCases.map { ($0, Preferences.shared[$0]) })
        draftStart = Preferences.shared.startLocation
        draftLanguage = Preferences.shared.appLanguage
        draftHotKey = Preferences.shared.hotKey
        draftLoginItem = LoginItem.isEnabled
        draftMenuStyle = Preferences.shared.contextMenuStyle
        refreshAll()
    }

    private func value(_ option: FolderOption) -> Bool { draft[option] ?? Preferences.shared[option] }

    private func set(_ option: FolderOption, _ value: Bool) {
        draft[option] = value
        refreshAll()
    }

    private var isDirty: Bool {
        draftStart != Preferences.shared.startLocation || draftLanguage != Preferences.shared.appLanguage
            || draftHotKey != Preferences.shared.hotKey || draftMenuStyle != Preferences.shared.contextMenuStyle
            || draftLoginItem != LoginItem.isEnabled || draft.contains { Preferences.shared[$0.key] != $0.value }
    }

    private func refreshAll() {
        refreshers.forEach { $0() }
        if let index = StartLocation.available.firstIndex(of: draftStart) { startPopup.selectItem(at: index) }
        if let index = AppLanguage.allCases.firstIndex(of: draftLanguage) { languagePopup.selectItem(at: index) }
        hotKeyPopup.selectItem(at: HotKeyChoice.allCases.firstIndex(of: draftHotKey) ?? 0)
        menuStylePopup.selectItem(at: ContextMenuStyle.allCases.firstIndex(of: draftMenuStyle) ?? 0)
        loginBox.state = draftLoginItem ? .on : .off
        applyButton.isEnabled = isDirty
        let name = DefaultFileManager.displayName(of: DefaultFileManager.folderHandler)
        defaultStatus.stringValue = String(localized: "Folders opened from other apps currently open in \(name).")
        let viewer = DefaultFileManager.displayName(of: DefaultFileManager.fileViewer)
        revealStatus.stringValue = String(localized: "“Show in Finder” in other apps currently opens \(viewer).")
    }

    // MARK: Layout

    private func build() {
        tabView.tabViewType = .noTabsNoBorder
        tabView.translatesAutoresizingMaskIntoConstraints = false
        for (title, content) in [(String(localized: "General"), generalTab()), (String(localized: "View"), viewTab()), (String(localized: "Search"), searchTab())] {
            let item = NSTabViewItem(identifier: title)
            item.label = title
            item.view = content
            tabView.addTabViewItem(item)
        }
        tabControl.onSelect = { [weak self] index in
            self?.tabView.selectTabViewItem(at: index)
            self?.fitHeight()
        }

        let card = BorderedCardView()
        card.showsSurfaceFill = false
        card.addSubview(tabView)
        NSLayoutConstraint.activate([
            tabView.topAnchor.constraint(equalTo: card.topAnchor),
            tabView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            tabView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            tabView.bottomAnchor.constraint(equalTo: card.bottomAnchor),
        ])

        let ok = NSButton(title: String(localized: "OK"), target: self, action: #selector(okPressed))
        ok.keyEquivalent = "\r"
        let cancel = NSButton(title: String(localized: "Cancel"), target: self, action: #selector(cancelPressed))
        cancel.keyEquivalent = "\u{1b}"
        applyButton.target = self
        applyButton.action = #selector(applyPressed)
        for button in [ok, cancel, applyButton] {
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true
        }
        let buttons = NSStackView(views: [ok, cancel, applyButton])
        buttons.spacing = 8
        buttons.translatesAutoresizingMaskIntoConstraints = false

        let content = WindowBackgroundView()
        contentHeight = content.heightAnchor.constraint(equalToConstant: 700)
        content.addSubview(tabControl)
        content.addSubview(card)
        content.addSubview(buttons)
        NSLayoutConstraint.activate([
            tabControl.topAnchor.constraint(equalTo: content.topAnchor, constant: 14),
            tabControl.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            card.topAnchor.constraint(equalTo: tabControl.bottomAnchor, constant: 10),
            card.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -16),
            buttons.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 12),
            buttons.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -16),
            buttons.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -14),
            content.widthAnchor.constraint(equalToConstant: 512),
            contentHeight,
        ])
        window?.contentView = content
    }

    /// A tab page: rows top to bottom, with "Restore Defaults" at the bottom right. It scrolls when the
    /// screen is too short for it.
    private func page(_ rows: [NSView], restore: Selector, stretchLast: Bool = false) -> NSView {
        let stack = NSStackView(views: rows)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 9
        stack.translatesAutoresizingMaskIntoConstraints = false
        let restoreButton = NSButton(title: String(localized: "Restore Defaults"), target: self, action: restore)
        restoreButton.translatesAutoresizingMaskIntoConstraints = false
        let view = FlippedView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        view.addSubview(restoreButton)
        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.hasVerticalScroller = true
        scroll.autohidesScrollers = true
        scroll.documentView = view
        let fill = view.heightAnchor.constraint(equalTo: scroll.contentView.heightAnchor)
        fill.priority = .defaultLow
        var constraints = [
            view.topAnchor.constraint(equalTo: scroll.contentView.topAnchor),
            view.leadingAnchor.constraint(equalTo: scroll.contentView.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: scroll.contentView.trailingAnchor),
            view.heightAnchor.constraint(greaterThanOrEqualTo: scroll.contentView.heightAnchor),
            fill,
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            restoreButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            restoreButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -12),
        ]
        if stretchLast {
            constraints.append(restoreButton.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 10))
        } else {
            constraints.append(restoreButton.topAnchor.constraint(greaterThanOrEqualTo: stack.bottomAnchor, constant: 10))
        }
        NSLayoutConstraint.activate(constraints)
        for row in rows { row.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true }
        return scroll
    }

    /// A titled crisp card with an accent icon on the left, matching Explorer's Folder Options groups.
    private func group(_ title: String, symbol: String?, _ rows: [NSView]) -> NSView {
        let heading = NSTextField.label(title, size: 12, weight: .semibold, color: .labelColor)
        heading.setContentCompressionResistancePriority(.required, for: .vertical)
        let card = BorderedCardView()
        let inner = NSStackView(views: rows)
        inner.orientation = .vertical
        inner.alignment = .leading
        inner.spacing = 6
        inner.translatesAutoresizingMaskIntoConstraints = false
        inner.setClippingResistancePriority(.required, for: .vertical)
        inner.setHuggingPriority(.required, for: .vertical)
        for row in rows {
            row.setContentCompressionResistancePriority(.required, for: .vertical)
        }
        card.addSubview(inner)

        var leading = inner.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12)
        if let symbol {
            let icon = NSImageView(image: NSImage.symbol(symbol, size: 22) ?? NSImage())
            icon.contentTintColor = .controlAccentColor
            icon.imageScaling = .scaleProportionallyDown
            icon.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview(icon)
            NSLayoutConstraint.activate([
                icon.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
                icon.topAnchor.constraint(equalTo: card.topAnchor, constant: 9),
                icon.widthAnchor.constraint(equalToConstant: 28),
                icon.heightAnchor.constraint(equalToConstant: 28),
            ])
            leading = inner.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 10)
        }
        NSLayoutConstraint.activate([
            leading,
            inner.topAnchor.constraint(equalTo: card.topAnchor, constant: 9),
            inner.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            inner.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -9),
        ])
        for row in rows where row is NSTextField {
            row.widthAnchor.constraint(lessThanOrEqualTo: inner.widthAnchor).isActive = true
        }

        let wrapper = NSView()
        wrapper.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(heading)
        wrapper.addSubview(card)
        NSLayoutConstraint.activate([
            heading.topAnchor.constraint(equalTo: wrapper.topAnchor),
            heading.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: 2),
            heading.trailingAnchor.constraint(lessThanOrEqualTo: wrapper.trailingAnchor),
            card.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 4),
            card.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor),
        ])
        return wrapper
    }

    private func check(_ title: String, _ option: FolderOption, inverted: Bool = false, enabledWhen: (() -> Bool)? = nil, confirm: ((Bool) -> Bool)? = nil) -> NSButton {
        let button = ClosureButton(checkboxWithTitle: title)
        button.handler = { [weak self, weak button] in
            guard let self, let button else { return }
            let checked = button.state == .on
            if let confirm, !confirm(checked) {
                self.refreshAll()
                return
            }
            self.set(option, checked != inverted)
        }
        refreshers.append { [weak self, weak button] in
            guard let self, let button else { return }
            button.state = (self.value(option) != inverted) ? .on : .off
            button.isEnabled = enabledWhen?() ?? true
        }
        return button
    }

    private func radio(_ title: String, _ option: FolderOption, is value: Bool, enabledWhen: (() -> Bool)? = nil) -> NSButton {
        let button = ClosureButton(radioButtonWithTitle: title)
        button.handler = { [weak self] in self?.set(option, value) }
        refreshers.append { [weak self, weak button] in
            guard let self, let button else { return }
            button.state = self.value(option) == value ? .on : .off
            button.isEnabled = enabledWhen?() ?? true
        }
        return button
    }

    private func indented(_ view: NSView, by amount: CGFloat = 20) -> NSView {
        let wrapper = NSView()
        wrapper.translatesAutoresizingMaskIntoConstraints = false
        view.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(view)
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: amount),
            view.trailingAnchor.constraint(lessThanOrEqualTo: wrapper.trailingAnchor),
            view.topAnchor.constraint(equalTo: wrapper.topAnchor),
            view.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor),
        ])
        return wrapper
    }

    private func note(_ text: String, width: CGFloat = 378) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = .systemFont(ofSize: 11.5)
        label.textColor = .secondaryLabelColor
        label.preferredMaxLayoutWidth = width
        label.translatesAutoresizingMaskIntoConstraints = false
        label.maximumNumberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.setContentHuggingPriority(.required, for: .vertical)
        return label
    }

    // MARK: General

    private func generalTab() -> NSView {
        for location in StartLocation.available { startPopup.addItem(withTitle: location.title) }
        startPopup.target = self
        startPopup.action = #selector(startChanged)
        for language in AppLanguage.allCases { languagePopup.addItem(withTitle: language.title) }
        languagePopup.target = self
        languagePopup.action = #selector(languageChanged)

        startPopup.widthAnchor.constraint(equalToConstant: 210).isActive = true
        languagePopup.widthAnchor.constraint(equalToConstant: 210).isActive = true

        let openToLabel = NSTextField.label(String(localized: "Open Arbor to:"), size: 12, color: .secondaryLabelColor)
        openToLabel.alignment = .right
        let langLabel = NSTextField.label(String(localized: "Language:"), size: 12, color: .secondaryLabelColor)
        langLabel.alignment = .right

        let startGrid = NSGridView(views: [
            [openToLabel, startPopup],
            [langLabel, languagePopup],
        ])
        startGrid.column(at: 0).xPlacement = .trailing
        startGrid.column(at: 0).width = 112
        startGrid.column(at: 1).xPlacement = .fill
        startGrid.yPlacement = .center
        startGrid.rowSpacing = 8
        startGrid.columnSpacing = 10
        startGrid.row(at: 0).height = 24
        startGrid.row(at: 1).height = 24
        startGrid.setContentHuggingPriority(.required, for: .vertical)
        startGrid.setContentCompressionResistancePriority(.required, for: .vertical)
        startGrid.translatesAutoresizingMaskIntoConstraints = false

        let startIcon = NSImageView(image: NSImage.symbol("house", size: 22) ?? NSImage())
        startIcon.contentTintColor = .controlAccentColor
        startIcon.imageScaling = .scaleProportionallyDown
        startIcon.translatesAutoresizingMaskIntoConstraints = false

        let startCard = BorderedCardView()
        startCard.addSubview(startIcon)
        startCard.addSubview(startGrid)
        NSLayoutConstraint.activate([
            startIcon.leadingAnchor.constraint(equalTo: startCard.leadingAnchor, constant: 12),
            startIcon.topAnchor.constraint(equalTo: startCard.topAnchor, constant: 9),
            startIcon.widthAnchor.constraint(equalToConstant: 28),
            startIcon.heightAnchor.constraint(equalToConstant: 28),

            startGrid.topAnchor.constraint(equalTo: startCard.topAnchor, constant: 9),
            startGrid.leadingAnchor.constraint(equalTo: startIcon.trailingAnchor, constant: 10),
            startGrid.trailingAnchor.constraint(lessThanOrEqualTo: startCard.trailingAnchor, constant: -12),
            startGrid.bottomAnchor.constraint(equalTo: startCard.bottomAnchor, constant: -9),
        ])

        for choice in HotKeyChoice.allCases { hotKeyPopup.addItem(withTitle: choice.title) }
        hotKeyPopup.target = self
        hotKeyPopup.action = #selector(hotKeyChanged)
        hotKeyPopup.widthAnchor.constraint(greaterThanOrEqualToConstant: 112).isActive = true
        loginBox.target = self
        loginBox.action = #selector(loginChanged)
        loginBox.font = .systemFont(ofSize: 12)
        let hotKeyRow = NSStackView(views: [NSTextField.label(String(localized: "Open a window from any app:"), size: 12), hotKeyPopup])
        hotKeyRow.alignment = .centerY
        hotKeyRow.spacing = 8
        let launch = group(String(localized: "Open from anywhere"), symbol: "keyboard", [
            hotKeyRow,
            loginBox,
            note(String(localized: "Like Win+E on Windows. The shortcut works while Arbor is running, so turn on Open Arbor at login too.")),
        ])

        let singleClick: () -> Bool = { [weak self] in self?.value(.singleClickToOpen) ?? false }
        let browse = group(String(localized: "Browse folders"), symbol: "macwindow.on.rectangle", [
            check(String(localized: "Enable tabs (multiple tabs in one window)"), .enableTabs),
            radio(String(localized: "Open each folder in the same window"), .openFoldersInNewWindow, is: false),
            radio(String(localized: "Open each folder in its own window"), .openFoldersInNewWindow, is: true),
        ])
        let click = group(String(localized: "Click items as follows"), symbol: "cursorarrow.click", [
            radio(String(localized: "Single-click to open an item (point to select)"), .singleClickToOpen, is: true),
            indented(radio(String(localized: "Always underline icon titles"), .underlineOnlyOnHover, is: false, enabledWhen: singleClick)),
            indented(radio(String(localized: "Underline icon titles only when I point at them"), .underlineOnlyOnHover, is: true, enabledWhen: singleClick)),
            radio(String(localized: "Double-click to open an item (single-click to select)"), .singleClickToOpen, is: false),
        ])

        let clearButton = NSButton(title: String(localized: "Clear"), target: self, action: #selector(clearHistory))
        let clearRow = NSStackView(views: [NSTextField.label(String(localized: "Clear Arbor history"), size: 12), clearButton])
        clearRow.alignment = .centerY
        clearRow.spacing = 12
        let privacy = group(String(localized: "Privacy"), symbol: "hand.raised", [
            check(String(localized: "Show recently used files (in Go › Recent Files)"), .showRecentFiles),
            check(String(localized: "Show frequently used folders (in the navigation pane)"), .showFrequentFolders),
            clearRow,
        ])

        let makeDefault = NSButton(title: String(localized: "Make Arbor the Default"), target: self, action: #selector(makeDefault))
        let restoreFinder = NSButton(title: String(localized: "Restore Finder"), target: self, action: #selector(restoreFinder))
        let defaultButtons = NSStackView(views: [makeDefault, restoreFinder])
        defaultButtons.alignment = .centerY
        defaultButtons.spacing = 8
        for status in [revealStatus, defaultStatus] {
            status.maximumNumberOfLines = 2
            status.lineBreakMode = .byWordWrapping
            status.preferredMaxLayoutWidth = 378
        }
        let viewer = group(String(localized: "Default folder viewer"), symbol: "folder", [
            defaultButtons, revealStatus, defaultStatus,
            note(String(localized: "macOS keeps Finder for the Desktop and the Dock, and recent versions don't let another app open folders.")),
        ])

        // The sandboxed store build can't change which app opens folders.
        let groups = Edition.canSetDefaultFolderViewer ? [startCard, launch, browse, click, privacy, viewer] : [startCard, launch, browse, click, privacy]
        return page(groups, restore: #selector(restoreGeneral))
    }

    // MARK: View

    private func viewTab() -> NSView {
        let applyFolders = NSButton(title: String(localized: "Apply to Folders"), target: self, action: #selector(applyToFolders))
        let resetFolders = NSButton(title: String(localized: "Reset Folders"), target: self, action: #selector(resetFolders))
        let folderButtons = NSStackView(views: [applyFolders, resetFolders])
        folderButtons.alignment = .centerY
        folderButtons.spacing = 8
        let folderViews = group(String(localized: "Folder views"), symbol: "folder", [
            note(String(localized: "You can apply this view (such as Details or Icons) to all folders.")),
            folderButtons,
        ])

        for style in ContextMenuStyle.allCases { menuStylePopup.addItem(withTitle: style.title) }
        menuStylePopup.target = self
        menuStylePopup.action = #selector(menuStyleChanged)
        let styleRow = NSStackView(views: [NSTextField.label(String(localized: "Layout:")), menuStylePopup])
        styleRow.spacing = 8
        let rightClick = group(String(localized: "Right-click menu"), symbol: "contextualmenu.and.cursorarrow", [
            styleRow,
            note(String(localized: "Open with and Services come from the apps installed on this Mac. Hold ⌥ while right-clicking, or press Shift+F10, for the full menu.")),
        ])

        let list = AdvancedSettingsList()
        list.add(header: String(localized: "Files and Folders"), symbol: "folder.fill", level: 0)
        list.add(check(String(localized: "Always show icons, never thumbnails"), .alwaysShowIcons), level: 1)
        list.add(check(String(localized: "Always show menus"), .showMenuBar), level: 1)
        list.add(check(String(localized: "Display file icon on thumbnails"), .fileIconOnThumbnails), level: 1)
        list.add(check(String(localized: "Display file size information in folder tips"), .folderTipSize), level: 1)
        list.add(check(String(localized: "Display the full path in the title bar"), .fullPathInTitleBar), level: 1)
        let captionButtons = check(String(localized: "Windows-style window buttons"), .windowsCaptionButtons)
        captionButtons.toolTip = String(localized: "Minimize, maximize and close on the right of the title bar, as in Windows.")
        list.add(captionButtons, level: 1)
        list.add(header: String(localized: "Hidden files and folders"), symbol: "folder", level: 1)
        list.add(radio(String(localized: "Don't show hidden files, folders, or drives"), .showHidden, is: false), level: 2)
        list.add(radio(String(localized: "Show hidden files, folders, and drives"), .showHidden, is: true), level: 2)
        list.add(check(String(localized: "Hide empty drives"), .hideEmptyDrives), level: 1)
        list.add(check(String(localized: "Hide extensions for known file types"), .showExtensions, inverted: true), level: 1)
        list.add(check(String(localized: "Hide protected operating system files (Recommended)"), .hideProtectedSystemFiles, confirm: { [weak self] checked in
            checked || self?.confirmShowProtectedFiles() == true
        }), level: 1)
        list.add(check(String(localized: "Restore previous folder windows at launch"), .restoreWindowsAtLaunch), level: 1)
        list.add(check(String(localized: "Show pop-up description for folder and desktop items"), .popUpDescriptions), level: 1)
        list.add(check(String(localized: "Show preview handlers in preview pane"), .previewHandlers), level: 1)
        list.add(check(String(localized: "Show status bar"), .showStatusBar), level: 1)
        list.add(check(String(localized: "Use Backspace to go back (otherwise it deletes)"), .backspaceGoesBack), level: 1)
        list.add(check(String(localized: "Use check boxes to select items"), .itemCheckBoxes), level: 1)
        list.add(header: String(localized: "When typing into list view"), symbol: "folder", level: 1)
        list.add(radio(String(localized: "Automatically type into the Search Box"), .typeIntoSearchBox, is: true), level: 2)
        list.add(radio(String(localized: "Select the typed item in the view"), .typeIntoSearchBox, is: false), level: 2)
        list.add(header: String(localized: "Navigation pane"), symbol: "sidebar.left", level: 0)
        list.add(check(String(localized: "Expand to open folder"), .expandToOpenFolder), level: 1)
        list.add(check(String(localized: "Show This Mac"), .showThisMac), level: 1)
        list.setContentHuggingPriority(.defaultLow, for: .vertical)
        // The list scrolls by itself, so the page asks only for a comfortable part of it.
        list.heightAnchor.constraint(greaterThanOrEqualToConstant: 180).isActive = true
        let comfortable = list.heightAnchor.constraint(equalToConstant: 380)
        comfortable.priority = NSLayoutConstraint.Priority(200)
        comfortable.isActive = true

        let advancedLabel = NSTextField.label(String(localized: "Advanced settings:"), size: 12, weight: .semibold, color: .labelColor)
        advancedLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        return page([folderViews, rightClick, advancedLabel, list], restore: #selector(restoreView), stretchLast: true)
    }

    // MARK: Search

    private func searchTab() -> NSView {
        let how = group(String(localized: "How to search"), symbol: "magnifyingglass", [
            note(String(localized: "Arbor searches folders directly, so every folder is treated as a non-indexed location. Results appear as they're found.")),
        ])
        let nonIndexed = group(String(localized: "When searching non-indexed locations"), symbol: "folder.badge.gearshape", [
            check(String(localized: "Include system directories"), .searchSystemDirectories),
            check(String(localized: "Include compressed files (ZIP)"), .searchCompressedFiles),
            check(String(localized: "Always search file names and contents (this might take several minutes)"), .searchFileContents),
        ])
        return page([how, nonIndexed], restore: #selector(restoreSearch))
    }

    // MARK: Actions

    @objc private func hotKeyChanged() {
        draftHotKey = HotKeyChoice.allCases[max(0, hotKeyPopup.indexOfSelectedItem)]
        refreshAll()
    }

    @objc private func loginChanged() {
        draftLoginItem = loginBox.state == .on
        refreshAll()
    }

    @objc private func startChanged() {
        let choices = StartLocation.available
        guard choices.indices.contains(startPopup.indexOfSelectedItem) else { return }
        draftStart = choices[startPopup.indexOfSelectedItem]
        refreshAll()
    }

    @objc private func languageChanged() {
        let choices = AppLanguage.allCases
        guard choices.indices.contains(languagePopup.indexOfSelectedItem) else { return }
        draftLanguage = choices[languagePopup.indexOfSelectedItem]
        refreshAll()
    }

    private func restore(_ options: [FolderOption]) {
        for option in options { draft[option] = option.defaultValue }
        refreshAll()
    }

    @objc private func restoreGeneral() {
        draftStart = .home
        draftLanguage = .system
        draftHotKey = .off
        restore(FolderOption.generalTab)
    }

    @objc private func restoreView() {
        draftMenuStyle = .grouped
        restore(FolderOption.viewTab)
    }

    @objc private func menuStyleChanged() {
        let choices = ContextMenuStyle.allCases
        guard choices.indices.contains(menuStylePopup.indexOfSelectedItem) else { return }
        draftMenuStyle = choices[menuStylePopup.indexOfSelectedItem]
        refreshAll()
    }
    @objc private func restoreSearch() { restore(FolderOption.searchTab) }

    @objc private func applyPressed() {
        let languageChanged = draftLanguage != Preferences.shared.appLanguage
        if languageChanged {
            Preferences.shared.appLanguage = draftLanguage
        }
        Preferences.shared.apply(draft, startLocation: draftStart)
        if draftMenuStyle != Preferences.shared.contextMenuStyle { Preferences.shared.contextMenuStyle = draftMenuStyle }
        if draftHotKey != Preferences.shared.hotKey {
            Preferences.shared.hotKey = draftHotKey
            if !GlobalHotKey.shared.apply(draftHotKey) {
                let alert = NSAlert()
                alert.messageText = String(localized: "Another app is already using \(draftHotKey.title).")
                alert.informativeText = String(localized: "Choose a different shortcut.")
                alert.runModal()
            }
        }
        if draftLoginItem != LoginItem.isEnabled, let problem = LoginItem.set(draftLoginItem) {
            let alert = NSAlert()
            alert.messageText = String(localized: "Arbor couldn't change Open at login.")
            alert.informativeText = problem
            alert.runModal()
            draftLoginItem = LoginItem.isEnabled
        }
        refreshAll()
        if languageChanged {
            promptRestartForLanguage()
        }
    }

    private func promptRestartForLanguage() {
        let alert = NSAlert()
        alert.messageText = String(localized: "Restart Arbor to apply the new language?")
        alert.informativeText = String(localized: "The language change will take effect the next time Arbor opens.")
        alert.addButton(withTitle: String(localized: "Restart Now"))
        alert.addButton(withTitle: String(localized: "Later"))
        if alert.runModal() == .alertFirstButtonReturn {
            let config = NSWorkspace.OpenConfiguration()
            config.createsNewApplicationInstance = true
            NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config) { _, _ in
                DispatchQueue.main.async { NSApp.terminate(nil) }
            }
        }
    }

    @objc private func okPressed() {
        applyPressed()
        window?.close()
    }

    @objc private func cancelPressed() {
        window?.close()
    }

    private func confirm(_ message: String, info: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = info
        alert.alertStyle = .warning
        alert.addButton(withTitle: String(localized: "Yes"))
        alert.addButton(withTitle: String(localized: "No"))
        return alert.runModal() == .alertFirstButtonReturn
    }

    private func confirmShowProtectedFiles() -> Bool {
        confirm(
            String(localized: "Warning"),
            info: String(localized: "You have chosen to display protected operating system files (such as .DS_Store and the system folders at the top of your startup disk). macOS needs these files to run properly. Deleting or editing them can make your Mac unusable.\n\nAre you sure you want to display these files?")
        )
    }

    @objc private func applyToFolders() {
        guard let browser = AppDelegate.shared.frontmostBrowser,
              confirm(String(localized: "Folder Views"), info: String(localized: "Do you want all folders to match this folder's view settings?")) else { return }
        FolderViewStore.shared.applyToAllFolders(browser.viewSettings)
        NotificationCenter.default.post(name: .arborPreferencesChanged, object: nil)
    }

    @objc private func resetFolders() {
        guard confirm(String(localized: "Folder Views"), info: String(localized: "Do you want to reset all folders to the default view settings?")) else { return }
        FolderViewStore.shared.reset()
        NotificationCenter.default.post(name: .arborPreferencesChanged, object: nil)
    }

    @objc private func clearHistory() {
        RecentItems.shared.clear()
    }

    @objc private func makeDefault() { makeFileManager(Bundle.main.bundleURL) }

    @objc private func restoreFinder() { makeFileManager(DefaultFileManager.finder) }

    private func makeFileManager(_ app: URL) {
        DefaultFileManager.make(app) { [weak self] error in
            if let error { FileOperationService.shared.present(error, window: self?.window) }
            self?.refreshAll()
        }
    }
}

/// A checkbox or radio button that runs a closure.
final class ClosureButton: NSButton {
    var handler: (() -> Void)?

    convenience init(checkboxWithTitle title: String) {
        self.init(frame: .zero)
        setButtonType(.switch)
        self.title = title
        configure()
    }

    convenience init(radioButtonWithTitle title: String) {
        self.init(frame: .zero)
        setButtonType(.radio)
        self.title = title
        configure()
    }

    /// A push button whose click runs `handler`.
    convenience init(title: String, handler: @escaping () -> Void) {
        self.init(frame: .zero)
        setButtonType(.momentaryPushIn)
        bezelStyle = .push
        self.title = title
        configure()
        font = .systemFont(ofSize: 13)
        self.handler = handler
        translatesAutoresizingMaskIntoConstraints = false
    }

    private func configure() {
        target = self
        action = #selector(fire)
        font = .systemFont(ofSize: 12)
    }

    @objc private func fire() { handler?() }
}

/// The scrolling tree of check boxes and radio buttons under "Advanced settings:".
final class AdvancedSettingsList: NSScrollView {
    private let stack = NSStackView()

    override var wantsUpdateLayer: Bool { true }

    init() {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        wantsLayer = true
        borderType = .noBorder
        hasVerticalScroller = true
        autohidesScrollers = false
        drawsBackground = true
        backgroundColor = .textBackgroundColor
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 4
        stack.edgeInsets = NSEdgeInsets(top: 8, left: 10, bottom: 8, right: 10)
        stack.translatesAutoresizingMaskIntoConstraints = false
        let document = FlippedView()
        document.translatesAutoresizingMaskIntoConstraints = false
        document.addSubview(stack)
        documentView = document
        NSLayoutConstraint.activate([
            document.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            document.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            document.topAnchor.constraint(equalTo: contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: document.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: document.trailingAnchor),
            stack.topAnchor.constraint(equalTo: document.topAnchor),
            stack.bottomAnchor.constraint(equalTo: document.bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func updateLayer() {
        super.updateLayer()
        effectiveAppearance.performAsCurrentDrawingAppearance {
            let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            layer?.cornerRadius = ArborMetrics.controlCornerRadius
            layer?.cornerCurve = .continuous
            layer?.masksToBounds = true
            layer?.borderColor = (isDark ? NSColor(white: 1, alpha: 0.14) : NSColor(white: 0, alpha: 0.15)).cgColor
            layer?.borderWidth = 1
        }
    }

    func add(header title: String, symbol: String, level: Int) {
        let icon = NSImageView(image: NSImage.symbol(symbol, size: 12) ?? NSImage())
        icon.contentTintColor = .systemYellow
        icon.imageScaling = .scaleProportionallyDown
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 14).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 14).isActive = true
        let label = NSTextField.label(title, size: 12, weight: .medium)
        let row = NSStackView(views: [icon, label])
        row.alignment = .centerY
        row.spacing = 6
        add(row, level: level)
    }

    func add(_ control: NSView, level: Int) {
        let row = NSView()
        row.translatesAutoresizingMaskIntoConstraints = false
        control.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(control)
        NSLayoutConstraint.activate([
            control.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: CGFloat(level) * 20),
            control.trailingAnchor.constraint(lessThanOrEqualTo: row.trailingAnchor),
            control.topAnchor.constraint(equalTo: row.topAnchor),
            control.bottomAnchor.constraint(equalTo: row.bottomAnchor),
        ])
        stack.addArrangedSubview(row)
        // Hold every row to the list's width: a label too long for one line then wraps in place
        // instead of pushing its row out to the left.
        row.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -(stack.edgeInsets.left + stack.edgeInsets.right)).isActive = true
    }
}
