import AppKit
import CoreServices
import CryptoKit
import ImageIO

/// Explorer's multi-tab Properties dialog (⌘I / ⌥Return): General, Details (EXIF + SHA-256/MD5), and Permissions.
final class PropertiesWindowController: NSWindowController, NSWindowDelegate, NSTextFieldDelegate {
    private static var open: [PropertiesWindowController] = []

    @discardableResult
    /// `knownItems`: the items as the folder view already loaded them, so a big selection isn't read
    /// from disk again here (Select All in 20,000 files, then ⌥Return).
    static func show(for urls: [URL], knownItems: [FileItem]? = nil) -> PropertiesWindowController {
        let controller = PropertiesWindowController(urls: urls, knownItems: knownItems)
        open.append(controller)
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
        return controller
    }

    private var urls: [URL]
    private var nameField: NSTextField?
    private var originalName: String = ""
    private var tabControl: ArborTabControl?
    private let tabView = NSTabView()
    private let sizeLabel = NSTextField.label(String(localized: "Calculating…"))
    private let diskSizeLabel = NSTextField.label(String(localized: "Calculating…"))
    private let containsLabel = NSTextField.label(String(localized: "Calculating…"))
    private let sha256Field = NSTextField.label("—", size: 11, color: .secondaryLabelColor)
    private let md5Field = NSTextField.label("—", size: 11, color: .secondaryLabelColor)
    private let hashButton = NSButton(title: String(localized: "Calculate Checksums"), target: nil, action: nil)
    private let copyShaButton = NSButton(title: String(localized: "Copy"), target: nil, action: nil)
    private let copyMd5Button = NSButton(title: String(localized: "Copy"), target: nil, action: nil)
    private var permCheckboxes: [(bit: Int, button: NSButton)] = []
    private let octalLabel = NSTextField.label("", size: 12, color: .secondaryLabelColor)
    private let cancelFlag = CancellationFlag()
    /// The mode the item had when the window opened (special bits included), to show what's checked.
    private var originalMode = 0
    /// The Locked and Hidden states the window opened with (nil when the selection is mixed).
    private var initialLocked: Bool?
    private var initialHidden: Bool?
    /// Changes wait here until OK or Apply, as in Explorer; Cancel drops them.
    private var draft = PropertiesDraft()
    private let applyButton = NSButton(title: String(localized: "Apply"), target: nil, action: nil)

    private let knownItems: [FileItem]?

    private init(urls: [URL], knownItems: [FileItem]?) {
        self.urls = urls
        self.knownItems = knownItems?.count == urls.count ? knownItems : nil
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: 440),
            styleMask: [.titled, .closable, .utilityWindow],
            backing: .buffered,
            defer: false
        )
        panel.isReleasedWhenClosed = false
        panel.isFloatingPanel = false
        panel.hidesOnDeactivate = false
        super.init(window: panel)
        panel.delegate = self
        build()
        panel.center()
        // A drive's used space is known; counting every file on it would take minutes.
        if volume == nil { calculateSize() }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func selectTab(at index: Int) {
        guard index >= 0, index < tabView.numberOfTabViewItems else { return }
        tabControl?.select(index: index, notify: false)
        tabView.selectTabViewItem(at: index)
    }

    private var single: URL? { urls.count == 1 ? urls[0] : nil }

    /// The drive this window is about, if it's about one. From the cached list, so it never waits on a share.
    private lazy var volume: VolumeInfo? = {
        guard let single, single.isVolumeRoot else { return nil }
        let key = single.lexicalPathKey
        return VolumeService.mountedVolumes().first { $0.url.lexicalPathKey == key }
    }()

    private func build() {
        guard let window else { return }
        let items = knownItems ?? urls.compactMap { FileItem(url: $0) }
        let folders = items.filter(\.isFolder).count
        let files = items.count - folders

        let title: String
        if let single {
            title = Location.displayName(of: single)
        } else {
            title = String(localized: "\(files) Files, \(folders) Folders")
        }
        window.title = String(localized: "\(title) Properties")

        tabView.tabViewType = .noTabsNoBorder
        tabView.translatesAutoresizingMaskIntoConstraints = false

        var tabTitles = [String(localized: "General")]
        let generalItem = NSTabViewItem(identifier: "general")
        generalItem.label = String(localized: "General")
        generalItem.view = volume.map(buildDriveTab) ?? buildGeneralTab(items: items, folders: folders, files: files, title: title)
        tabView.addTabViewItem(generalItem)

        if let single, let item = items.first {
            if volume == nil {
                tabTitles.append(String(localized: "Details"))
                let detailsItem = NSTabViewItem(identifier: "details")
                detailsItem.label = String(localized: "Details")
                detailsItem.view = buildDetailsTab(url: single, item: item)
                tabView.addTabViewItem(detailsItem)
            }

            tabTitles.append(String(localized: "Permissions"))
            let permItem = NSTabViewItem(identifier: "permissions")
            permItem.label = String(localized: "Permissions")
            permItem.view = buildPermissionsTab(url: single)
            tabView.addTabViewItem(permItem)
        }

        let control = ArborTabControl(titles: tabTitles)
        control.onSelect = { [weak self] index in
            self?.tabView.selectTabViewItem(at: index)
        }
        tabControl = control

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
        let cancel = NSButton(title: String(localized: "Cancel"), target: self, action: #selector(closeWindow))
        cancel.keyEquivalent = "\u{1b}"
        applyButton.target = self
        applyButton.action = #selector(applyPressed)
        applyButton.isEnabled = false
        for button in [ok, cancel, applyButton] { button.widthAnchor.constraint(greaterThanOrEqualToConstant: 80).isActive = true }
        // Explorer's order: OK, Cancel, Apply — on the Mac the default button sits on the right.
        let buttons = NSStackView(views: [applyButton, cancel, ok])
        buttons.spacing = 8
        buttons.translatesAutoresizingMaskIntoConstraints = false

        let content = WindowBackgroundView()
        content.addSubview(control)
        content.addSubview(card)
        content.addSubview(buttons)
        NSLayoutConstraint.activate([
            control.topAnchor.constraint(equalTo: content.topAnchor, constant: 14),
            control.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            card.topAnchor.constraint(equalTo: control.bottomAnchor, constant: 10),
            card.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -16),
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 312),
            buttons.topAnchor.constraint(equalTo: card.bottomAnchor, constant: 12),
            buttons.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -16),
            buttons.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -14),
            content.widthAnchor.constraint(equalToConstant: 468),
        ])
        window.contentView = content
    }

    // MARK: General Tab

    /// Explorer's General page for a drive: type, file system, used and free space, capacity and a chart.
    private func buildDriveTab(_ volume: VolumeInfo) -> NSView {
        let icon = NSImageView(image: IconCache.icon(for: volume.url))
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 42).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 42).isActive = true
        let name = NSTextField.label(volume.name, size: 15, weight: .semibold)
        name.isSelectable = true
        name.lineBreakMode = .byTruncatingMiddle
        name.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let header = NSStackView(views: [icon, name])
        header.spacing = 14

        func divider() -> NSView {
            let line = NSBox()
            line.boxType = .separator
            return line
        }
        func caption(_ text: String) -> NSTextField {
            let label = NSTextField.label(text + ":", color: .secondaryLabelColor)
            label.alignment = .right
            return label
        }
        func value(_ text: String) -> NSTextField {
            let label = NSTextField.label(text)
            label.isSelectable = true
            label.lineBreakMode = .byTruncatingMiddle
            label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            return label
        }
        func grid(_ rows: [[NSView]]) -> NSGridView {
            let grid = NSGridView(views: rows)
            grid.column(at: 0).xPlacement = .trailing
            grid.column(at: 0).width = 130
            grid.column(at: 1).xPlacement = .fill
            grid.yPlacement = .center
            grid.rowSpacing = 6
            grid.columnSpacing = 10
            grid.setContentHuggingPriority(.required, for: .vertical)
            return grid
        }
        /// A caption with the colour the chart uses for it.
        func legend(_ text: String, _ color: NSColor) -> NSView {
            let row = NSStackView(views: [DriveUsageChart.Swatch(color: color), caption(text)])
            row.spacing = 6
            return row
        }

        let chart = DriveUsageChart(fraction: volume.usedFraction)
        let chartRow = NSStackView(views: [chart])
        chartRow.orientation = .vertical
        chartRow.alignment = .centerX

        let sections: [NSView] = [
            header, divider(),
            grid([
                [caption(String(localized: "Type")), value(volume.typeDescription)],
                [caption(String(localized: "File system")), value(volume.format ?? "—")],
            ]), divider(),
            grid([
                [legend(String(localized: "Used space"), DriveUsageChart.usedColor(volume.usedFraction)), value(Format.bytesWithExact(volume.usedCapacity))],
                [legend(String(localized: "Free space"), DriveUsageChart.freeColor), value(Format.bytesWithExact(volume.availableCapacity))],
                [caption(String(localized: "Capacity")), value(Format.bytesWithExact(volume.totalCapacity))],
            ]),
            chartRow,
        ]
        let stack = NSStackView(views: sections)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.edgeInsets = NSEdgeInsets(top: 16, left: 18, bottom: 16, right: 18)
        stack.translatesAutoresizingMaskIntoConstraints = false
        for section in sections { section.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -36).isActive = true }

        let container = NSView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor),
        ])
        return container
    }

    private func buildGeneralTab(items: [FileItem], folders: Int, files: Int, title: String) -> NSView {
        let fm = FileManager.default
        let icon = NSImageView(image: single.map { IconCache.icon(for: $0) } ?? (NSImage(named: NSImage.multipleDocumentsName) ?? NSImage()))
        icon.imageScaling = .scaleProportionallyUpOrDown
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 42).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 42).isActive = true

        // Full-width Explorer-style filename input field (editable for single renameable items).
        let canRename = single.map { !$0.isVolumeRoot && $0.pathKey != fm.realHomeDirectory.pathKey } ?? false
        originalName = single?.lastPathComponent ?? title
        let name = NSTextField()
        name.stringValue = originalName
        name.isBezeled = true
        name.bezelStyle = .squareBezel
        name.drawsBackground = true
        name.isEditable = canRename
        name.isSelectable = true
        name.usesSingleLineMode = true
        name.cell?.isScrollable = true
        name.cell?.wraps = false
        name.font = .systemFont(ofSize: 13)
        name.translatesAutoresizingMaskIntoConstraints = false
        name.setContentHuggingPriority(.defaultLow, for: .horizontal)
        name.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        name.delegate = self
        nameField = name

        let header = NSStackView(views: [icon, name])
        header.orientation = .horizontal
        header.alignment = .centerY
        header.spacing = 14
        header.translatesAutoresizingMaskIntoConstraints = false

        func makeDivider() -> NSView {
            let line = NSBox()
            line.boxType = .separator
            line.translatesAutoresizingMaskIntoConstraints = false
            return line
        }

        func makeGrid(_ pairs: [(String, NSView)]) -> NSGridView {
            let rows: [[NSView]] = pairs.map { label, value in
                let caption = NSTextField.label(label + ":", color: .secondaryLabelColor)
                caption.alignment = .right
                return [caption, value]
            }
            let grid = NSGridView(views: rows)
            grid.column(at: 0).xPlacement = .trailing
            grid.column(at: 0).width = 104
            grid.column(at: 1).xPlacement = .fill
            grid.yPlacement = .center
            grid.rowSpacing = 6
            grid.columnSpacing = 10
            grid.setContentHuggingPriority(.required, for: .vertical)
            grid.translatesAutoresizingMaskIntoConstraints = false
            return grid
        }

        func textValue(_ text: String) -> NSTextField {
            let value = NSTextField.label(text)
            value.isSelectable = true
            value.lineBreakMode = .byTruncatingMiddle
            value.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            return value
        }

        var typePairs: [(String, NSView)] = []
        if let single, let item = items.first {
            typePairs.append((String(localized: "Type of file"), textValue(item.isFolder ? String(localized: "File folder") : "\(item.kind)\(item.fileExtension.isEmpty ? "" : " (.\(item.fileExtension))")")))
            if !item.isFolder {
                // Explorer's "Opens with: … Change…".
                let appName = textValue("")
                let refresh: () -> Void = { [weak appName] in
                    appName?.stringValue = NSWorkspace.shared.urlForApplication(toOpen: single).map(OpenWithService.displayName(of:)) ?? "—"
                }
                refresh()
                let change = ClosureButton(title: String(localized: "Change…")) { [weak self] in
                    OpenWithPickerWindowController.present(for: [single], over: self?.window, completion: refresh)
                }
                change.controlSize = .small
                change.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
                let row = NSStackView(views: [appName, change])
                row.spacing = 8
                typePairs.append((String(localized: "Opens with"), row))
            }
        } else {
            typePairs.append((String(localized: "Type"), textValue(files > 0 && folders > 0 ? String(localized: "Multiple types") : (folders > 0 ? String(localized: "All of type File folder") : String(localized: "Multiple files")))))
        }

        let parents = Set(urls.map { $0.parentFolder.path })
        let rawLocation = parents.count == 1 ? parents.first! : String(localized: "Various folders")
        #if DEBUG
        let shownLocation = parents.count == 1 ? DemoRedactor.redactPath(rawLocation) : rawLocation
        #else
        let shownLocation = rawLocation
        #endif
        var storagePairs: [(String, NSView)] = [
            (String(localized: "Location"), textValue(shownLocation)),
            (String(localized: "Size"), sizeLabel),
            (String(localized: "Size on disk"), diskSizeLabel),
        ]
        if folders > 0 { storagePairs.append((String(localized: "Contains"), containsLabel)) }

        var datePairs: [(String, NSView)] = []
        if let single {
            let values = try? single.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey, .contentAccessDateKey])
            datePairs = [
                (String(localized: "Created"), textValue(Format.longDate(values?.creationDate))),
                (String(localized: "Modified"), textValue(Format.longDate(values?.contentModificationDate))),
                (String(localized: "Accessed"), textValue(Format.longDate(values?.contentAccessDate))),
            ]
        }

        let locked = NSButton(checkboxWithTitle: String(localized: "Read-only (Locked)"), target: self, action: #selector(toggleLocked(_:)))
        let hidden = NSButton(checkboxWithTitle: String(localized: "Hidden"), target: self, action: #selector(toggleHidden(_:)))
        locked.allowsMixedState = true
        hidden.allowsMixedState = true
        // Hidden is in the loaded items. Locked needs a read per item: done here for a few items, and in
        // the background for a big selection (the box is unavailable until the answer is in).
        hidden.state = state(items.map(\.isHidden))
        initialHidden = hidden.state == .mixed ? nil : hidden.state == .on
        let showLocked: ([Bool]) -> Void = { [weak self, weak locked] values in
            guard let self, let locked else { return }
            locked.state = self.state(values)
            locked.isEnabled = true
            self.initialLocked = locked.state == .mixed ? nil : locked.state == .on
        }
        let lockedFlags: ([URL]) -> [Bool] = { urls in
            urls.map { (try? $0.resourceValues(forKeys: [.isUserImmutableKey]))?.isUserImmutable ?? false }
        }
        if urls.count <= 64 {
            showLocked(lockedFlags(urls))
        } else {
            locked.isEnabled = false
            let urls = self.urls
            DispatchQueue.global(qos: .userInitiated).async {
                let values = lockedFlags(urls)
                DispatchQueue.main.async { showLocked(values) }
            }
        }
        let attributes = NSStackView(views: [locked, hidden])
        attributes.orientation = .horizontal
        attributes.alignment = .centerY
        attributes.spacing = 16
        var attrPairs: [(String, NSView)] = [(String(localized: "Attributes"), attributes)]
        if single != nil, let item = items.first, !item.tags.isEmpty {
            let tagRow = NSStackView()
            tagRow.orientation = .horizontal
            tagRow.alignment = .centerY
            tagRow.spacing = 6
            if let dots = FinderTags.dotsImage(for: item.tags, diameter: 8, maxCount: 5) {
                let dotsView = NSImageView(image: dots)
                dotsView.imageScaling = .scaleNone
                tagRow.addArrangedSubview(dotsView)
            }
            tagRow.addArrangedSubview(textValue(item.tags.map(\.displayName).joined(separator: ", ")))
            attrPairs.append((String(localized: "Tags"), tagRow))
        }

        var sections: [NSView] = [header, makeDivider(), makeGrid(typePairs), makeDivider(), makeGrid(storagePairs)]
        if !datePairs.isEmpty {
            sections.append(makeDivider())
            sections.append(makeGrid(datePairs))
        }
        sections.append(makeDivider())
        sections.append(makeGrid(attrPairs))

        let stack = NSStackView(views: sections)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.edgeInsets = NSEdgeInsets(top: 16, left: 18, bottom: 16, right: 18)
        stack.translatesAutoresizingMaskIntoConstraints = false
        for section in sections {
            section.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -36).isActive = true
        }

        let container = NSView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor),
        ])
        return container
    }

    // MARK: Details Tab (EXIF / Media Metadata + SHA-256 / MD5 Checksums)

    private func buildDetailsTab(url: URL, item: FileItem) -> NSView {
        var rows: [[NSView]] = []
        func addRow(_ label: String, _ value: String) {
            let caption = NSTextField.label(label + ":", color: .secondaryLabelColor)
            caption.alignment = .right
            let body = NSTextField.label(value)
            body.isSelectable = true
            body.lineBreakMode = .byTruncatingMiddle
            rows.append([caption, body])
        }

        if let typeID = item.contentType?.identifier {
            addRow(String(localized: "Content Type"), typeID)
        }
        if !item.isFolder {
            if let source = CGImageSourceCreateWithURL(url as CFURL, nil),
               let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] {
                if let w = props[kCGImagePropertyPixelWidth] as? Int,
                   let h = props[kCGImagePropertyPixelHeight] as? Int, w > 0, h > 0 {
                    addRow(String(localized: "Dimensions"), "\(w) × \(h) px")
                }
                if let colorModel = props[kCGImagePropertyColorModel] as? String {
                    addRow(String(localized: "Color model"), colorModel)
                }
                if let dpi = props[kCGImagePropertyDPIWidth] as? Double, dpi > 0 {
                    addRow(String(localized: "Resolution"), "\(Int(dpi.rounded())) DPI")
                }
                if let tiff = props[kCGImagePropertyTIFFDictionary] as? [CFString: Any] {
                    let make = tiff[kCGImagePropertyTIFFMake] as? String
                    let model = tiff[kCGImagePropertyTIFFModel] as? String
                    let camera = [make, model].compactMap { $0?.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " ")
                    if !camera.isEmpty { addRow(String(localized: "Camera"), camera) }
                }
                if let exif = props[kCGImagePropertyExifDictionary] as? [CFString: Any] {
                    if let fNumber = exif[kCGImagePropertyExifFNumber] as? Double {
                        addRow(String(localized: "Aperture"), String(format: "f/%.1f", fNumber))
                    }
                    if let focal = exif[kCGImagePropertyExifFocalLength] as? Double {
                        addRow(String(localized: "Focal length"), String(format: "%.0f mm", focal))
                    }
                    if let iso = (exif[kCGImagePropertyExifISOSpeedRatings] as? [Int])?.first {
                        addRow("ISO", "\(iso)")
                    }
                }
            } else if let mdItem = MDItemCreateWithURL(kCFAllocatorDefault, url as CFURL) {
                if let w = MDItemCopyAttribute(mdItem, kMDItemPixelWidth) as? Int,
                   let h = MDItemCopyAttribute(mdItem, kMDItemPixelHeight) as? Int, w > 0, h > 0 {
                    addRow(String(localized: "Dimensions"), "\(w) × \(h) px")
                }
                if let duration = MDItemCopyAttribute(mdItem, kMDItemDurationSeconds) as? Double, duration > 0 {
                    let total = Int(duration.rounded())
                    let text = total >= 3600
                        ? String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
                        : String(format: "%02d:%02d", total / 60, total % 60)
                    addRow(String(localized: "Duration"), text)
                }
                if let pages = MDItemCopyAttribute(mdItem, kMDItemNumberOfPages) as? Int, pages > 0 {
                    addRow(String(localized: "Pages"), "\(pages)")
                }
            }
        }

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.edgeInsets = NSEdgeInsets(top: 16, left: 18, bottom: 16, right: 18)
        stack.translatesAutoresizingMaskIntoConstraints = false

        if !rows.isEmpty {
            let grid = NSGridView(views: rows)
            grid.column(at: 0).xPlacement = .trailing
            grid.column(at: 0).width = 108
            grid.column(at: 1).xPlacement = .fill
            grid.yPlacement = .center
            grid.rowSpacing = 6
            grid.columnSpacing = 10
            grid.translatesAutoresizingMaskIntoConstraints = false
            stack.addArrangedSubview(grid)
            grid.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -36).isActive = true
        }

        if !item.isFolder {
            let sep = NSBox()
            sep.boxType = .separator
            stack.addArrangedSubview(sep)
            sep.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -36).isActive = true

            let hashTitle = NSTextField.label(String(localized: "Checksums"), size: 12, weight: .semibold)
            stack.addArrangedSubview(hashTitle)

            sha256Field.font = .monospacedSystemFont(ofSize: 10.5, weight: .regular)
            sha256Field.isSelectable = true
            sha256Field.lineBreakMode = .byTruncatingMiddle
            sha256Field.setContentHuggingPriority(.defaultLow, for: .horizontal)
            sha256Field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            md5Field.font = .monospacedSystemFont(ofSize: 10.5, weight: .regular)
            md5Field.isSelectable = true
            md5Field.lineBreakMode = .byTruncatingMiddle
            md5Field.setContentHuggingPriority(.defaultLow, for: .horizontal)
            md5Field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

            copyShaButton.controlSize = .small
            copyShaButton.bezelStyle = .rounded
            copyShaButton.target = self
            copyShaButton.action = #selector(copySha256)
            copyShaButton.isEnabled = false
            copyShaButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true

            copyMd5Button.controlSize = .small
            copyMd5Button.bezelStyle = .rounded
            copyMd5Button.target = self
            copyMd5Button.action = #selector(copyMd5)
            copyMd5Button.isEnabled = false
            copyMd5Button.widthAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true

            let shaLabel = NSTextField.label("SHA-256:", size: 11, color: .secondaryLabelColor)
            shaLabel.alignment = .right
            shaLabel.widthAnchor.constraint(equalToConstant: 58).isActive = true
            let md5Label = NSTextField.label("MD5:", size: 11, color: .secondaryLabelColor)
            md5Label.alignment = .right
            md5Label.widthAnchor.constraint(equalToConstant: 58).isActive = true

            let shaRow = NSStackView(views: [shaLabel, sha256Field, copyShaButton])
            shaRow.distribution = .fill
            shaRow.alignment = .centerY
            shaRow.spacing = 8
            let md5Row = NSStackView(views: [md5Label, md5Field, copyMd5Button])
            md5Row.distribution = .fill
            md5Row.alignment = .centerY
            md5Row.spacing = 8
            stack.addArrangedSubview(shaRow)
            stack.addArrangedSubview(md5Row)
            shaRow.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -36).isActive = true
            md5Row.widthAnchor.constraint(equalTo: stack.widthAnchor, constant: -36).isActive = true

            hashButton.bezelStyle = .rounded
            hashButton.controlSize = .small
            hashButton.target = self
            hashButton.action = #selector(calculateChecksums)
            stack.addArrangedSubview(hashButton)
        }

        let container = NSView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor),
        ])
        return container
    }

    @objc private func calculateChecksums() {
        guard let url = single else { return }
        hashButton.isEnabled = false
        sha256Field.stringValue = String(localized: "Calculating…")
        md5Field.stringValue = String(localized: "Calculating…")
        let flag = cancelFlag
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let handle = try? FileHandle(forReadingFrom: url) else {
                DispatchQueue.main.async {
                    self?.sha256Field.stringValue = String(localized: "Unavailable")
                    self?.md5Field.stringValue = String(localized: "Unavailable")
                    self?.hashButton.isEnabled = true
                }
                return
            }
            defer { try? handle.close() }
            var sha = SHA256()
            var md5 = Insecure.MD5()
            while !flag.isCancelled {
                let chunk = try? handle.read(upToCount: 1024 * 1024)
                guard let chunk, !chunk.isEmpty else { break }
                sha.update(data: chunk)
                md5.update(data: chunk)
            }
            guard !flag.isCancelled else { return }
            let shaHex = sha.finalize().map { String(format: "%02x", $0) }.joined()
            let md5Hex = md5.finalize().map { String(format: "%02x", $0) }.joined()
            DispatchQueue.main.async {
                self?.sha256Field.stringValue = shaHex
                self?.md5Field.stringValue = md5Hex
                self?.copyShaButton.isEnabled = true
                self?.copyMd5Button.isEnabled = true
                self?.hashButton.isEnabled = true
            }
        }
    }

    @objc private func copySha256() { FileClipboard.shared.copyText(sha256Field.stringValue) }
    @objc private func copyMd5() { FileClipboard.shared.copyText(md5Field.stringValue) }

    // MARK: Permissions Tab

    private func buildPermissionsTab(url: URL) -> NSView {
        let attrs = (try? FileManager.default.attributesOfItem(atPath: url.path)) ?? [:]
        let mode = (attrs[.posixPermissions] as? Int) ?? 0o644
        originalMode = mode
        let owner = (attrs[.ownerAccountName] as? String) ?? "—"
        let group = (attrs[.groupOwnerAccountName] as? String) ?? "—"

        let infoLabel = NSTextField.label(String(localized: "Owner: \(owner)   Group: \(group)"), size: 12, color: .secondaryLabelColor)

        permCheckboxes = []
        let specs: [(String, Int, Int, Int)] = [
            (String(localized: "Owner"), 0o400, 0o200, 0o100),
            (String(localized: "Group"), 0o040, 0o020, 0o010),
            (String(localized: "Everyone"), 0o004, 0o002, 0o001),
        ]
        var rows: [[NSView]] = [[
            NSView(),
            NSTextField.label(String(localized: "Read"), size: 11, weight: .medium, color: .secondaryLabelColor),
            NSTextField.label(String(localized: "Write"), size: 11, weight: .medium, color: .secondaryLabelColor),
            NSTextField.label(String(localized: "Execute"), size: 11, weight: .medium, color: .secondaryLabelColor),
        ]]
        for (title, rBit, wBit, xBit) in specs {
            let label = NSTextField.label(title + ":", color: .secondaryLabelColor)
            label.alignment = .right
            func box(_ bit: Int, _ access: String) -> NSButton {
                let b = NSButton(checkboxWithTitle: "", target: self, action: #selector(permissionChanged))
                b.imagePosition = .imageOnly
                b.state = (mode & bit) != 0 ? .on : .off
                // The box has no title of its own; VoiceOver reads it as "Owner, Read".
                b.setAccessibilityLabel("\(title), \(access)")
                permCheckboxes.append((bit, b))
                return b
            }
            rows.append([label, box(rBit, String(localized: "Read")), box(wBit, String(localized: "Write")), box(xBit, String(localized: "Execute"))])
        }

        let grid = NSGridView(views: rows)
        grid.column(at: 0).xPlacement = .trailing
        grid.column(at: 0).width = 96
        for col in 1...3 {
            grid.column(at: col).xPlacement = .center
            grid.column(at: col).width = 68
        }
        grid.yPlacement = .center
        grid.rowSpacing = 10
        grid.columnSpacing = 12

        octalLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        updateOctalLabel(mode: mode)

        let stack = NSStackView(views: [infoLabel, grid, octalLabel])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 14
        stack.edgeInsets = NSEdgeInsets(top: 16, left: 18, bottom: 16, right: 18)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let container = NSView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor),
        ])
        return container
    }

    private func updateOctalLabel(mode: Int) {
        octalLabel.stringValue = String(localized: "POSIX mode: \(String(format: "%04o", mode & 0o7777))")
    }

    @objc private func permissionChanged() {
        var checked = 0
        for (bit, button) in permCheckboxes where button.state == .on {
            checked |= bit
        }
        draft.permissionBits = checked == originalMode & 0o777 ? nil : checked
        updateOctalLabel(mode: PropertiesDraft.mode(keepingSpecialBitsOf: originalMode, checked: checked))
        draftChanged()
    }

    private func draftChanged() {
        applyButton.isEnabled = !draft.isEmpty || renamePending
    }

    private var typedName: String? {
        guard single != nil, let field = nameField, field.isEditable else { return nil }
        let typed = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        return typed.isEmpty || typed == originalName ? nil : typed
    }

    private var renamePending: Bool { typedName != nil }

    func controlTextDidChange(_ obj: Notification) { draftChanged() }

    // MARK: Size & Attributes

    private func state(_ values: [Bool]) -> NSControl.StateValue {
        if values.allSatisfy({ $0 }) { return .on }
        if values.allSatisfy({ !$0 }) { return .off }
        return .mixed
    }

    /// Walks folders in the background, updating the size as it goes (like Explorer's ticking counter).
    private func calculateSize() {
        let urls = self.urls
        let flag = cancelFlag
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            // A total without a folder Arbor can't read would be wrong (0 bytes for that folder alone).
            if urls.contains(where: { !flag.isCancelled && DirectoryLoader.isUnreadable($0) }) {
                DispatchQueue.main.async {
                    for label in [self?.sizeLabel, self?.diskSizeLabel, self?.containsLabel] { label?.stringValue = String(localized: "Unknown") }
                }
                return
            }
            var bytes: Int64 = 0
            var allocated: Int64 = 0
            var fileCount = 0
            var folderCount = 0
            var lastUpdate = Date()
            let keys: Set<URLResourceKey> = [.isDirectoryKey, .fileSizeKey, .totalFileAllocatedSizeKey, .isSymbolicLinkKey]

            func add(_ url: URL) {
                guard let values = try? url.resourceValues(forKeys: keys) else { return }
                if values.isDirectory == true, values.isSymbolicLink != true {
                    folderCount += 1
                } else {
                    fileCount += 1
                    bytes += Int64(values.fileSize ?? 0)
                    allocated += Int64(values.totalFileAllocatedSize ?? values.fileSize ?? 0)
                }
            }

            for url in urls {
                let isFolder = (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
                if !isFolder {
                    add(url)
                    continue
                }
                let enumerator = FileManager().enumerator(at: url, includingPropertiesForKeys: Array(keys), options: [], errorHandler: { _, _ in true })
                while let child = enumerator?.nextObject() as? URL {
                    if flag.isCancelled { return }
                    add(child)
                    if Date().timeIntervalSince(lastUpdate) > 0.2 {
                        lastUpdate = Date()
                        let snapshot = (bytes, allocated, fileCount, folderCount)
                        DispatchQueue.main.async { self?.showSize(snapshot, done: false) }
                    }
                }
            }
            let snapshot = (bytes, allocated, fileCount, folderCount)
            DispatchQueue.main.async { self?.showSize(snapshot, done: true) }
        }
    }

    private func showSize(_ value: (Int64, Int64, Int, Int), done: Bool) {
        sizeLabel.stringValue = Format.bytesWithExact(value.0) + (done ? "" : "…")
        diskSizeLabel.stringValue = Format.bytesWithExact(value.1) + (done ? "" : "…")
        containsLabel.stringValue = String(localized: "\(Format.number(Int64(value.2))) Files, \(Format.number(Int64(value.3))) Folders")
    }

    @objc private func toggleLocked(_ sender: NSButton) {
        let on = sender.state != .off
        sender.state = on ? .on : .off
        draft.locked = on == initialLocked ? nil : on
        draftChanged()
    }

    @objc private func toggleHidden(_ sender: NSButton) {
        let on = sender.state != .off
        sender.state = on ? .on : .off
        draft.hidden = on == initialHidden ? nil : on
        draftChanged()
    }

    /// Writes the pending changes in a safe order (see `PropertiesDraft.steps`). Returns false, leaving
    /// the window open, when a step fails.
    private func applyChanges() -> Bool {
        var ok = true
        for step in draft.steps(rename: typedName) {
            do {
                switch step {
                case .setLocked(let on):
                    try setFlags { $0.isUserImmutable = on }
                    initialLocked = on
                case .setHidden(let on):
                    try setFlags { $0.isHidden = on }
                    initialHidden = on
                case .rename(let name):
                    guard let single, let renamed = FileOperationService.shared.rename(single, to: name, window: window) else {
                        ok = false
                        break
                    }
                    urls = [renamed]
                    originalName = renamed.lastPathComponent
                    window?.title = String(localized: "\(Location.displayName(of: renamed)) Properties")
                case .setPermissions(let checked):
                    guard let single else { continue }
                    // Read the mode again now: setuid, setgid and sticky are kept as they are on disk.
                    let current = (try? FileManager.default.attributesOfItem(atPath: single.path)[.posixPermissions] as? Int) ?? originalMode
                    let mode = PropertiesDraft.mode(keepingSpecialBitsOf: current, checked: checked)
                    try FileManager.default.setAttributes([.posixPermissions: mode], ofItemAtPath: single.path)
                    originalMode = mode
                }
            } catch {
                FileOperationService.shared.present(error, window: window)
                ok = false
            }
            if !ok { break }
            draft.markDone(step)
        }
        let folders = Array(Set(urls.map { $0.parentFolder.pathKey })).map { URL(fileURLWithPath: $0, isDirectory: true) }
        NotificationCenter.default.post(name: .arborFoldersChanged, object: nil, userInfo: ["folders": folders])
        draftChanged()
        return ok
    }

    private func setFlags(_ change: (inout URLResourceValues) -> Void) throws {
        for var url in urls {
            var values = URLResourceValues()
            change(&values)
            try url.setResourceValues(values)
        }
    }

    @objc private func applyPressed() {
        _ = applyChanges()
    }

    @objc private func okPressed() {
        guard applyChanges() else { return }
        window?.close()
    }

    @objc private func closeWindow() {
        window?.close()
    }

    func windowWillClose(_ notification: Notification) {
        cancelFlag.cancel()
        PropertiesWindowController.open.removeAll { $0 === self }
    }
}

/// The ring on a drive's Properties page: used space in the accent colour (red when nearly full), free
/// space in grey, and the percentage in the middle, as in Windows 11.
final class DriveUsageChart: NSView {
    private let fraction: Double

    static func usedColor(_ fraction: Double) -> NSColor { fraction > 0.9 ? .systemRed : .controlAccentColor }
    static let freeColor = NSColor.tertiaryLabelColor

    init(fraction: Double) {
        self.fraction = min(max(fraction, 0), 1)
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 116).isActive = true
        heightAnchor.constraint(equalToConstant: 116).isActive = true
        setAccessibilityElement(true)
        setAccessibilityRole(.image)
        setAccessibilityLabel(String(localized: "Used space") + ", " + percentage)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private var percentage: String { fraction.formatted(.percent.precision(.fractionLength(0))) }

    override func draw(_ dirtyRect: NSRect) {
        let line: CGFloat = 16
        let center = NSPoint(x: bounds.midX, y: bounds.midY)
        let radius = (min(bounds.width, bounds.height) - line) / 2
        func arc(from start: CGFloat, sweep: CGFloat, _ color: NSColor) {
            let path = NSBezierPath()
            path.appendArc(withCenter: center, radius: radius, startAngle: start, endAngle: start - sweep, clockwise: true)
            path.lineWidth = line
            color.setStroke()
            path.stroke()
        }
        // Clockwise from the top.
        let used = 360 * CGFloat(fraction)
        if used < 360 { arc(from: 90 - used, sweep: 360 - used, Self.freeColor) }
        if used > 0 { arc(from: 90, sweep: used, Self.usedColor(fraction)) }
        let text = NSAttributedString(string: percentage, attributes: [.font: NSFont.systemFont(ofSize: 18, weight: .semibold), .foregroundColor: NSColor.labelColor])
        let size = text.size()
        text.draw(at: NSPoint(x: center.x - size.width / 2, y: center.y - size.height / 2))
    }

    /// The small colour square beside a legend entry.
    final class Swatch: NSView {
        private let color: NSColor
        init(color: NSColor) {
            self.color = color
            super.init(frame: .zero)
            translatesAutoresizingMaskIntoConstraints = false
            widthAnchor.constraint(equalToConstant: 11).isActive = true
            heightAnchor.constraint(equalToConstant: 11).isActive = true
        }
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        override func draw(_ dirtyRect: NSRect) {
            color.setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 2, yRadius: 2).fill()
        }
    }
}
