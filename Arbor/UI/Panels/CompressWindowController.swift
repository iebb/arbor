import AppKit

/// 7-Zip–styled "Add to Archive" dialog: format, compression level, method, dictionary size,
/// split volumes, solid archive, metadata filtering, delete-after-compression, and password encryption.
final class CompressWindowController: NSWindowController {
    private let sources: [URL]
    private var destinationFolder: URL
    private let has7zCLI = ArchiveService.sevenZipExecutablePath() != nil

    private let archiveField = NSTextField()
    private let browseButton = NSButton(title: "…", target: nil, action: nil)
    private let formatPopup = NSPopUpButton()
    private let levelPopup = NSPopUpButton()
    private let methodPopup = NSPopUpButton()
    private let dictPopup = NSPopUpButton()
    private let splitCombo = NSComboBox()

    private let solidCheck = NSButton(checkboxWithTitle: String(localized: "Create solid archive"), target: nil, action: nil)
    private let metadataCheck = NSButton(checkboxWithTitle: String(localized: "Exclude macOS metadata (.DS_Store)"), target: nil, action: nil)
    private let deleteCheck = NSButton(checkboxWithTitle: String(localized: "Delete files after compression"), target: nil, action: nil)

    private let passwordSecure = NSSecureTextField()
    private let passwordPlain = NSTextField()
    private let confirmSecure = NSSecureTextField()
    private let confirmPlain = NSTextField()
    private let showPasswordCheck = NSButton(checkboxWithTitle: String(localized: "Show password"), target: nil, action: nil)
    private let encryptNamesCheck = NSButton(checkboxWithTitle: String(localized: "Encrypt file names"), target: nil, action: nil)
    private let engineNote = NSTextField.label("", size: 11, color: .secondaryLabelColor)

    private var availableMethods: [CompressionMethod] = []
    private var result: ArchiveCompressionOptions?

    private static let dictChoices: [(title: String, arg: String)] = [
        (String(localized: "Default"), ""),
        ("16 MB", "16m"),
        ("32 MB", "32m"),
        ("64 MB", "64m"),
        ("128 MB", "128m"),
        ("256 MB", "256m"),
    ]

    private static let splitChoices: [(title: String, arg: String)] = [
        (String(localized: "None"), ""),
        ("10M", "10m"),
        ("100M", "100m"),
        ("700M - CD", "700m"),
        ("1G", "1g"),
        ("4G - FAT32", "4g"),
    ]

    static func run(for sources: [URL], defaultFormat: ArchiveFormat = .sevenZip) -> ArchiveCompressionOptions? {
        guard !sources.isEmpty else { return nil }
        let controller = CompressWindowController(sources: sources, defaultFormat: defaultFormat)
        NSApp.runModal(for: controller.window!)
        controller.window?.orderOut(nil)
        return controller.result
    }

    #if DEBUG
    static func preview(for sources: [URL], defaultFormat: ArchiveFormat = .sevenZip) -> CompressWindowController {
        let controller = CompressWindowController(sources: sources, defaultFormat: defaultFormat)
        controller.showWindow(nil)
        return controller
    }
    #endif

    private init(sources: [URL], defaultFormat: ArchiveFormat) {
        self.sources = sources
        self.destinationFolder = sources[0].parentFolder
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 668, height: 396),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        panel.title = String(localized: "Add to Archive")
        panel.isReleasedWhenClosed = false
        super.init(window: panel)
        build(defaultFormat: defaultFormat)
        panel.layoutIfNeeded()
        panel.center()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func build(defaultFormat: ArchiveFormat) {
        guard let window else { return }

        let first = sources[0]
        let isFolder = (try? first.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
        let baseName = sources.count == 1
            ? NameGenerator.split(first.lastPathComponent, isFolder: isFolder).base
            : destinationFolder.lastPathComponent
        let initialName = NameGenerator.uniqueName(base: baseName.isEmpty ? String(localized: "Archive") : baseName, ext: defaultFormat.fileExtension) {
            FileManager.default.fileExists(atPath: destinationFolder.appendingPathComponent($0).path)
        }

        archiveField.stringValue = initialName
        archiveField.font = .systemFont(ofSize: 13)
        archiveField.bezelStyle = .roundedBezel
        archiveField.usesSingleLineMode = true
        archiveField.cell?.isScrollable = true
        archiveField.cell?.wraps = false
        archiveField.translatesAutoresizingMaskIntoConstraints = false
        archiveField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        archiveField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        browseButton.bezelStyle = .rounded
        browseButton.target = self
        browseButton.action = #selector(browseDestination)
        browseButton.translatesAutoresizingMaskIntoConstraints = false
        browseButton.widthAnchor.constraint(equalToConstant: 34).isActive = true

        let archiveHeader = NSTextField.label(String(localized: "Archive:"), size: 12, weight: .semibold, color: .labelColor)
        let archiveRow = NSStackView(views: [archiveField, browseButton])
        archiveRow.orientation = .horizontal
        archiveRow.alignment = .centerY
        archiveRow.spacing = 8
        archiveRow.translatesAutoresizingMaskIntoConstraints = false

        // Left column: Format / Level / Method / Dictionary / Split + Engine note
        for fmt in ArchiveFormat.allCases { formatPopup.addItem(withTitle: fmt.shortName) }
        if let idx = ArchiveFormat.allCases.firstIndex(of: defaultFormat) { formatPopup.selectItem(at: idx) }
        formatPopup.target = self
        formatPopup.action = #selector(formatChanged)

        for lvl in CompressionLevel.allCases { levelPopup.addItem(withTitle: lvl.title) }
        if let idx = CompressionLevel.allCases.firstIndex(of: .normal) { levelPopup.selectItem(at: idx) }
        levelPopup.target = self
        levelPopup.action = #selector(refreshControls)

        methodPopup.target = self
        methodPopup.action = #selector(refreshControls)

        for d in Self.dictChoices { dictPopup.addItem(withTitle: d.title) }

        splitCombo.isEditable = true
        splitCombo.completes = false
        for s in Self.splitChoices { splitCombo.addItem(withObjectValue: s.title) }
        splitCombo.selectItem(at: 0)

        let controlWidth: CGFloat = 152
        for control in [formatPopup, levelPopup, methodPopup, dictPopup, splitCombo] as [NSControl] {
            control.controlSize = .regular
            control.translatesAutoresizingMaskIntoConstraints = false
            control.widthAnchor.constraint(equalToConstant: controlWidth).isActive = true
        }

        func gridRow(_ caption: String, _ control: NSView) -> [NSView] {
            let lbl = NSTextField.label(caption, size: 12, color: .secondaryLabelColor)
            lbl.alignment = .right
            return [lbl, control]
        }

        let leftGrid = NSGridView(views: [
            gridRow(String(localized: "Archive format:"), formatPopup),
            gridRow(String(localized: "Compression level:"), levelPopup),
            gridRow(String(localized: "Compression method:"), methodPopup),
            gridRow(String(localized: "Dictionary size:"), dictPopup),
            gridRow(String(localized: "Split to volumes:"), splitCombo),
        ])
        leftGrid.translatesAutoresizingMaskIntoConstraints = false
        leftGrid.column(at: 0).xPlacement = .trailing
        leftGrid.column(at: 0).width = 132
        leftGrid.column(at: 1).xPlacement = .fill
        leftGrid.column(at: 1).width = controlWidth
        leftGrid.yPlacement = .center
        leftGrid.rowSpacing = 9
        leftGrid.columnSpacing = 10
        for rowIndex in 0..<leftGrid.numberOfRows {
            leftGrid.row(at: rowIndex).height = 24
        }
        leftGrid.setContentHuggingPriority(.required, for: .vertical)

        let engineSep = NSBox()
        engineSep.boxType = .separator
        engineSep.translatesAutoresizingMaskIntoConstraints = false

        engineNote.maximumNumberOfLines = 2
        engineNote.lineBreakMode = .byWordWrapping
        engineNote.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let leftCard = BorderedCardView()
        [leftGrid, engineSep, engineNote].forEach(leftCard.addSubview)
        NSLayoutConstraint.activate([
            leftGrid.topAnchor.constraint(equalTo: leftCard.topAnchor, constant: 14),
            leftGrid.leadingAnchor.constraint(equalTo: leftCard.leadingAnchor, constant: 12),
            leftGrid.trailingAnchor.constraint(equalTo: leftCard.trailingAnchor, constant: -12),

            engineSep.topAnchor.constraint(greaterThanOrEqualTo: leftGrid.bottomAnchor, constant: 14),
            engineSep.leadingAnchor.constraint(equalTo: leftCard.leadingAnchor, constant: 12),
            engineSep.trailingAnchor.constraint(equalTo: leftCard.trailingAnchor, constant: -12),

            engineNote.topAnchor.constraint(equalTo: engineSep.bottomAnchor, constant: 10),
            engineNote.leadingAnchor.constraint(equalTo: leftCard.leadingAnchor, constant: 12),
            engineNote.trailingAnchor.constraint(equalTo: leftCard.trailingAnchor, constant: -12),
            engineNote.bottomAnchor.constraint(equalTo: leftCard.bottomAnchor, constant: -12),
        ])
        let leftSection = makeSection(title: String(localized: "Compress"), card: leftCard)

        // Right top: Options card
        for check in [solidCheck, metadataCheck, deleteCheck, showPasswordCheck, encryptNamesCheck] {
            check.font = .systemFont(ofSize: 12.5)
            check.translatesAutoresizingMaskIntoConstraints = false
        }
        solidCheck.state = .on
        metadataCheck.state = .on
        deleteCheck.state = .off

        let optionsCard = BorderedCardView()
        let optionsViews: [NSView] = [solidCheck, metadataCheck, deleteCheck]
        layoutVertically(optionsViews, in: optionsCard, insetX: 12, insetTop: 11, insetBottom: 11, spacing: 8)
        let optionsSection = makeSection(title: String(localized: "Options"), card: optionsCard)

        // Right bottom: Encryption card
        passwordPlain.isHidden = true
        confirmPlain.isHidden = true
        for field in [passwordSecure, passwordPlain, confirmSecure, confirmPlain] as [NSTextField] {
            field.font = .systemFont(ofSize: 12.5)
            field.bezelStyle = .roundedBezel
            field.usesSingleLineMode = true
            field.cell?.isScrollable = true
            field.translatesAutoresizingMaskIntoConstraints = false
        }

        let pwStack = NSView()
        pwStack.translatesAutoresizingMaskIntoConstraints = false
        let cfStack = NSView()
        cfStack.translatesAutoresizingMaskIntoConstraints = false
        for (container, sec, plain) in [(pwStack, passwordSecure, passwordPlain), (cfStack, confirmSecure, confirmPlain)] {
            container.addSubview(sec)
            container.addSubview(plain)
            NSLayoutConstraint.activate([
                container.heightAnchor.constraint(equalToConstant: 24),
                sec.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                sec.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                sec.topAnchor.constraint(equalTo: container.topAnchor),
                sec.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                plain.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                plain.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                plain.topAnchor.constraint(equalTo: container.topAnchor),
                plain.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            ])
        }
        showPasswordCheck.target = self
        showPasswordCheck.action = #selector(toggleShowPassword)

        let enterPwLabel = NSTextField.label(String(localized: "Enter password:"), size: 11.5, color: .secondaryLabelColor)
        let confirmPwLabel = NSTextField.label(String(localized: "Reenter password:"), size: 11.5, color: .secondaryLabelColor)
        let encCard = BorderedCardView()
        layoutVertically(
            [enterPwLabel, pwStack, confirmPwLabel, cfStack, showPasswordCheck, encryptNamesCheck],
            in: encCard,
            insetX: 12,
            insetTop: 11,
            insetBottom: 12,
            spacing: 7,
            extraGapAfter: [1: 3, 3: 4],
            fullWidthIndices: [1, 3]
        )
        let encSection = makeSection(title: String(localized: "Encryption"), card: encCard)

        // Columns container: left and right share exact top & bottom edges.
        let columns = NSView()
        columns.translatesAutoresizingMaskIntoConstraints = false
        [leftSection, optionsSection, encSection].forEach(columns.addSubview)
        NSLayoutConstraint.activate([
            leftSection.topAnchor.constraint(equalTo: columns.topAnchor),
            leftSection.leadingAnchor.constraint(equalTo: columns.leadingAnchor),
            leftSection.widthAnchor.constraint(equalToConstant: 318),
            leftSection.bottomAnchor.constraint(equalTo: columns.bottomAnchor),

            optionsSection.topAnchor.constraint(equalTo: columns.topAnchor),
            optionsSection.leadingAnchor.constraint(equalTo: leftSection.trailingAnchor, constant: 16),
            optionsSection.trailingAnchor.constraint(equalTo: columns.trailingAnchor),

            encSection.topAnchor.constraint(equalTo: optionsSection.bottomAnchor, constant: 12),
            encSection.leadingAnchor.constraint(equalTo: optionsSection.leadingAnchor),
            encSection.trailingAnchor.constraint(equalTo: columns.trailingAnchor),
            encSection.bottomAnchor.constraint(equalTo: columns.bottomAnchor),
        ])

        // Footer
        let summary = NSTextField.label(String(localized: "Compressing \(Format.items(sources.count))"), size: 12, color: .secondaryLabelColor)
        let cancel = NSButton(title: String(localized: "Cancel"), target: self, action: #selector(cancelPressed))
        cancel.keyEquivalent = "\u{1b}"
        let ok = NSButton(title: String(localized: "OK"), target: self, action: #selector(okPressed))
        ok.keyEquivalent = "\r"
        cancel.translatesAutoresizingMaskIntoConstraints = false
        ok.translatesAutoresizingMaskIntoConstraints = false
        cancel.widthAnchor.constraint(greaterThanOrEqualToConstant: 82).isActive = true
        ok.widthAnchor.constraint(greaterThanOrEqualToConstant: 82).isActive = true

        let content = WindowBackgroundView()
        [archiveHeader, archiveRow, columns, summary, cancel, ok].forEach(content.addSubview)
        NSLayoutConstraint.activate([
            content.widthAnchor.constraint(equalToConstant: 668),

            archiveHeader.topAnchor.constraint(equalTo: content.topAnchor, constant: 16),
            archiveHeader.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),

            archiveRow.topAnchor.constraint(equalTo: archiveHeader.bottomAnchor, constant: 6),
            archiveRow.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            archiveRow.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),

            columns.topAnchor.constraint(equalTo: archiveRow.bottomAnchor, constant: 16),
            columns.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            columns.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),

            summary.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            summary.centerYAnchor.constraint(equalTo: ok.centerYAnchor),
            summary.trailingAnchor.constraint(lessThanOrEqualTo: cancel.leadingAnchor, constant: -12),

            ok.topAnchor.constraint(equalTo: columns.bottomAnchor, constant: 16),
            ok.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            ok.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16),

            cancel.centerYAnchor.constraint(equalTo: ok.centerYAnchor),
            cancel.trailingAnchor.constraint(equalTo: ok.leadingAnchor, constant: -8),
        ])
        window.contentView = content
        populateMethods()
        refreshControls()
    }

    private func makeSection(title: String, card: BorderedCardView) -> NSView {
        let heading = NSTextField.label(title, size: 12, weight: .semibold, color: .labelColor)
        let container = NSView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(heading)
        container.addSubview(card)
        NSLayoutConstraint.activate([
            heading.topAnchor.constraint(equalTo: container.topAnchor),
            heading.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 2),
            heading.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor),

            card.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 6),
            card.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])
        return container
    }

    private func layoutVertically(
        _ views: [NSView],
        in container: NSView,
        insetX: CGFloat,
        insetTop: CGFloat,
        insetBottom: CGFloat,
        spacing: CGFloat,
        extraGapAfter: [Int: CGFloat] = [:],
        fullWidthIndices: Set<Int> = []
    ) {
        var previous: NSView?
        for (index, subview) in views.enumerated() {
            subview.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(subview)
            subview.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: insetX).isActive = true
            if fullWidthIndices.contains(index) {
                subview.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -insetX).isActive = true
            } else {
                subview.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -insetX).isActive = true
            }
            if let prev = previous {
                let gap = spacing + (extraGapAfter[index - 1] ?? 0)
                subview.topAnchor.constraint(equalTo: prev.bottomAnchor, constant: gap).isActive = true
            } else {
                subview.topAnchor.constraint(equalTo: container.topAnchor, constant: insetTop).isActive = true
            }
            previous = subview
        }
        if let last = previous {
            last.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -insetBottom).isActive = true
        }
    }

    private var selectedFormat: ArchiveFormat {
        ArchiveFormat.allCases[max(0, formatPopup.indexOfSelectedItem)]
    }

    private var selectedLevel: CompressionLevel {
        CompressionLevel.allCases[max(0, levelPopup.indexOfSelectedItem)]
    }

    private var selectedMethod: CompressionMethod {
        guard availableMethods.indices.contains(methodPopup.indexOfSelectedItem) else { return .deflate }
        return availableMethods[methodPopup.indexOfSelectedItem]
    }

    private func populateMethods() {
        availableMethods = CompressionMethod.supported(for: selectedFormat, has7zCLI: has7zCLI)
        methodPopup.removeAllItems()
        for m in availableMethods { methodPopup.addItem(withTitle: m.rawValue) }
        methodPopup.selectItem(at: 0)
    }

    @objc private func formatChanged() {
        let fmt = selectedFormat
        let current = archiveField.stringValue.trimmingCharacters(in: .whitespaces)
        let dummyURL = URL(fileURLWithPath: current.isEmpty ? String(localized: "Archive") : current)
        let base = ArchiveFormat.strippedBaseName(for: dummyURL)
        archiveField.stringValue = "\(base.isEmpty ? String(localized: "Archive") : base).\(fmt.fileExtension)"
        populateMethods()
        refreshControls()
    }

    @objc private func refreshControls() {
        let fmt = selectedFormat
        let isStore = selectedLevel == .store || fmt == .tar
        levelPopup.isEnabled = fmt != .tar
        methodPopup.isEnabled = !isStore && availableMethods.count > 1
        dictPopup.isEnabled = fmt == .sevenZip && !isStore && has7zCLI
        solidCheck.isEnabled = fmt == .sevenZip && !isStore && has7zCLI
        splitCombo.isEnabled = ArchiveService.supportsSplitVolumes(fmt, has7zCLI: has7zCLI)

        let supportsPassword = ArchiveService.supportsPassword(fmt, has7zCLI: has7zCLI)
        passwordSecure.isEnabled = supportsPassword
        passwordPlain.isEnabled = supportsPassword
        confirmSecure.isEnabled = supportsPassword
        confirmPlain.isEnabled = supportsPassword
        showPasswordCheck.isEnabled = supportsPassword
        encryptNamesCheck.isEnabled = fmt == .sevenZip && has7zCLI

        if fmt == .sevenZip {
            engineNote.stringValue = has7zCLI
                ? String(localized: "Engine: 7-Zip CLI (AES-256 supported)")
                : String(localized: "Engine: Built-in macOS 7z (install p7zip for passwords)")
        } else if fmt == .zip {
            engineNote.stringValue = has7zCLI
                ? String(localized: "Engine: 7-Zip CLI (AES-256 supported)")
                : String(localized: "Engine: Native ZIP (passwords use weak ZipCrypto; install 7-Zip for AES-256)")
        } else {
            engineNote.stringValue = String(localized: "TAR formats do not support encryption")
        }
    }

    @objc private func toggleShowPassword() {
        let show = showPasswordCheck.state == .on
        if show {
            passwordPlain.stringValue = passwordSecure.stringValue
            confirmPlain.stringValue = confirmSecure.stringValue
        } else {
            passwordSecure.stringValue = passwordPlain.stringValue
            confirmSecure.stringValue = confirmPlain.stringValue
        }
        passwordSecure.isHidden = show
        confirmSecure.isHidden = show
        passwordPlain.isHidden = !show
        confirmPlain.isHidden = !show
    }

    @objc private func browseDestination() {
        let panel = NSSavePanel()
        panel.directoryURL = destinationFolder
        panel.nameFieldStringValue = archiveField.stringValue
        guard panel.runModal() == .OK, let url = panel.url else { return }
        destinationFolder = url.deletingLastPathComponent()
        archiveField.stringValue = url.lastPathComponent
        if let detected = ArchiveFormat.detect(for: url),
           let idx = ArchiveFormat.allCases.firstIndex(of: detected) {
            formatPopup.selectItem(at: idx)
            populateMethods()
            refreshControls()
        }
    }

    @objc private func okPressed() {
        let name = archiveField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { NSSound.beep(); return }

        // Only what the chosen format can use: a password typed under ZIP and left behind when switching
        // to TAR must not reach the archiver (it would be dropped and the archive left unprotected).
        let usesPassword = passwordSecure.isEnabled
        let pw = !usesPassword ? "" : (showPasswordCheck.state == .on ? passwordPlain.stringValue : passwordSecure.stringValue)
        let cf = !usesPassword ? "" : (showPasswordCheck.state == .on ? confirmPlain.stringValue : confirmSecure.stringValue)
        if !pw.isEmpty && pw != cf {
            let alert = NSAlert()
            alert.messageText = String(localized: "Passwords do not match.")
            alert.informativeText = String(localized: "Please enter the same password in both fields.")
            alert.runModal()
            return
        }

        let dictArg = Self.dictChoices.indices.contains(dictPopup.indexOfSelectedItem) ? Self.dictChoices[dictPopup.indexOfSelectedItem].arg : ""
        let rawSplit = splitCombo.isEnabled ? splitCombo.stringValue.trimmingCharacters(in: .whitespaces) : ""
        let splitArg: String
        if let preset = Self.splitChoices.first(where: { $0.title == rawSplit }) {
            splitArg = preset.arg
        } else {
            splitArg = rawSplit.lowercased()
        }

        result = ArchiveCompressionOptions(
            archiveName: name,
            destinationFolder: destinationFolder,
            format: selectedFormat,
            level: selectedLevel,
            method: selectedMethod,
            dictionarySize: dictArg,
            solidArchive: solidCheck.state == .on,
            splitVolumeSize: splitArg,
            password: pw,
            encryptFileNames: encryptNamesCheck.state == .on && !pw.isEmpty,
            deleteAfterCompression: deleteCheck.state == .on,
            excludeMacMetadata: metadataCheck.state == .on
        )
        NSApp.stopModal()
    }

    @objc private func cancelPressed() {
        result = nil
        NSApp.stopModal()
    }
}
