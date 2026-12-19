import AppKit
import UniformTypeIdentifiers

extension NSImage {
    /// A 16 pt copy for menus (never resize a shared cached image in place).
    var menuSized: NSImage {
        let copy = (self.copy() as? NSImage) ?? self
        copy.size = NSSize(width: 16, height: 16)
        return copy
    }

    static func symbol(_ name: String, size: CGFloat? = nil, weight: NSFont.Weight = .regular) -> NSImage? {
        let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)
        guard let size else { return image }
        return image?.withSymbolConfiguration(.init(pointSize: size, weight: weight))
    }
}

extension NSTextField {
    static func label(_ text: String = "", size: CGFloat = NSFont.systemFontSize, weight: NSFont.Weight = .regular, color: NSColor = .labelColor) -> NSTextField {
        let field = NSTextField(labelWithString: text)
        field.font = .systemFont(ofSize: size, weight: weight)
        field.textColor = color
        field.lineBreakMode = .byTruncatingTail
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }
}

/// A view that paints the active appearance's window background (keeps Light/Dark mode crisp).
final class WindowBackgroundView: NSView {
    override var wantsUpdateLayer: Bool { true }
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func updateLayer() {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor
        }
    }
}

/// A bordered card container whose subtle border and surface adapt cleanly to Light and Dark Mode.
final class BorderedCardView: NSView {
    var cornerRadius: CGFloat = ArborMetrics.cardCornerRadius { didSet { needsDisplay = true } }
    var showsSurfaceFill: Bool = true { didSet { needsDisplay = true } }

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
            layer?.cornerRadius = cornerRadius
            layer?.cornerCurve = .continuous
            layer?.masksToBounds = true
            if showsSurfaceFill {
                layer?.backgroundColor = (isDark ? NSColor(white: 1, alpha: 0.035) : NSColor(white: 0, alpha: 0.02)).cgColor
            } else {
                layer?.backgroundColor = NSColor.clear.cgColor
            }
            layer?.borderColor = (isDark ? NSColor(white: 1, alpha: 0.13) : NSColor(white: 0, alpha: 0.13)).cgColor
            layer?.borderWidth = 1
        }
    }
}

/// A label that lets clicks fall through to whatever is underneath.
final class PassthroughLabel: NSTextField {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

/// A flat toolbar button that highlights on hover, like Explorer's command bar.
final class HoverButton: NSButton {
    convenience init(symbol: String, title: String? = nil, toolTip: String, height: CGFloat = 28, target: AnyObject?, action: Selector?) {
        self.init(frame: .zero)
        self.image = symbol.isEmpty ? nil : NSImage.symbol(symbol, size: 14)
        self.title = title ?? ""
        self.imagePosition = title == nil ? .imageOnly : (symbol.isEmpty ? .noImage : .imageLeading)
        self.imageHugsTitle = true
        self.bezelStyle = .recessed
        self.showsBorderOnlyWhileMouseInside = true
        self.setButtonType(.momentaryPushIn)
        self.toolTip = toolTip
        // VoiceOver reads the image-only buttons by this name ("Cut"), not as a bare "button".
        if title == nil { setAccessibilityLabel(Self.spokenName(fromToolTip: toolTip)) }
        self.target = target
        self.action = action
        self.font = .systemFont(ofSize: 12.5)
        self.translatesAutoresizingMaskIntoConstraints = false
        if title == nil {
            widthAnchor.constraint(greaterThanOrEqualToConstant: height < 24 ? 26 : 30).isActive = true
        }
        heightAnchor.constraint(equalToConstant: height).isActive = true
    }

    /// The tooltip without its trailing shortcut: "Cut (⌘X)" → "Cut", "Refresh (F5)" → "Refresh".
    static func spokenName(fromToolTip tip: String) -> String {
        guard let open = tip.lastIndex(where: { $0 == "(" || $0 == "（" }),
              let last = tip.last, last == ")" || last == "）" else { return tip }
        let inside = tip[tip.index(after: open)..<tip.index(before: tip.endIndex)]
        let isShortcut = inside.contains(where: { "⌘⌥⌃⇧⌫←→↑↓".contains($0) })
            || inside.range(of: #"^F\d+$"#, options: .regularExpression) != nil
        guard isShortcut else { return tip }
        let name = tip[..<open].trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? tip : name
    }

    func popUp(_ menu: NSMenu) {
        let y = isFlipped ? bounds.maxY + 4 : -4
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: y), in: self)
    }
}

/// Shared visual geometry tokens so every control, selection highlight, card, and thumbnail uses crisp, minimal corners.
enum ArborMetrics {
    static let selectionCornerRadius: CGFloat = 4
    static let controlCornerRadius: CGFloat = 5
    static let cardCornerRadius: CGFloat = 5
    static let thumbnailCornerRadius: CGFloat = 3
    static let barHeight: CGFloat = 28
}

/// Crisp native AppKit tab strip that renders cleanly across macOS 14–26 (Light & Dark Mode)
/// without macOS 26 Liquid Glass black-bar artifacts on NSTabView/NSSegmentedControl.
final class ArborTabControl: NSView {
    var onSelect: ((Int) -> Void)?
    private(set) var selectedIndex: Int = 0
    private var titles: [String] = []
    private var buttons: [TabSegmentButton] = []
    private let stack = NSStackView()

    init(titles: [String]) {
        self.titles = titles
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        wantsLayer = true
        stack.orientation = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 2
        stack.edgeInsets = NSEdgeInsets(top: 2, left: 2, bottom: 2, right: 2)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 28),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        for (index, title) in titles.enumerated() {
            let btn = TabSegmentButton(title: title, tag: index, target: self, action: #selector(segmentClicked(_:)))
            buttons.append(btn)
            stack.addArrangedSubview(btn)
        }
        select(index: 0, notify: false)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func select(index: Int, notify: Bool = false) {
        guard buttons.indices.contains(index) else { return }
        selectedIndex = index
        for (i, btn) in buttons.enumerated() {
            btn.isSelectedSegment = (i == index)
        }
        if notify { onSelect?(index) }
    }

    override var wantsUpdateLayer: Bool { true }

    override func updateLayer() {
        effectiveAppearance.performAsCurrentDrawingAppearance {
            let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            layer?.cornerRadius = ArborMetrics.controlCornerRadius
            layer?.cornerCurve = .continuous
            layer?.backgroundColor = (isDark ? NSColor(white: 1, alpha: 0.08) : NSColor(white: 0, alpha: 0.06)).cgColor
            layer?.borderColor = (isDark ? NSColor(white: 1, alpha: 0.13) : NSColor(white: 0, alpha: 0.10)).cgColor
            layer?.borderWidth = 1
        }
    }

    @objc private func segmentClicked(_ sender: NSButton) {
        select(index: sender.tag, notify: true)
    }

    private final class TabSegmentButton: NSButton {
        var isSelectedSegment = false { didSet { updateAppearance() } }
        private var isHovered = false { didSet { updateAppearance() } }

        init(title: String, tag: Int, target: AnyObject, action: Selector) {
            super.init(frame: .zero)
            self.title = title
            self.tag = tag
            self.target = target
            self.action = action
            isBordered = false
            setButtonType(.momentaryChange)
            wantsLayer = true
            font = .systemFont(ofSize: 12.5, weight: .medium)
            translatesAutoresizingMaskIntoConstraints = false
            widthAnchor.constraint(greaterThanOrEqualToConstant: 82).isActive = true
            heightAnchor.constraint(equalToConstant: 24).isActive = true
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

        override func updateTrackingAreas() {
            super.updateTrackingAreas()
            trackingAreas.forEach(removeTrackingArea)
            addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self))
        }

        override func mouseEntered(with event: NSEvent) { isHovered = true }
        override func mouseExited(with event: NSEvent) { isHovered = false }

        override func viewDidChangeEffectiveAppearance() {
            super.viewDidChangeEffectiveAppearance()
            updateAppearance()
        }

        private func updateAppearance() {
            effectiveAppearance.performAsCurrentDrawingAppearance {
                let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                layer?.cornerRadius = 3.5
                layer?.cornerCurve = .continuous
                if isSelectedSegment {
                    layer?.backgroundColor = (isDark ? NSColor(white: 0.28, alpha: 1) : NSColor.white).cgColor
                    layer?.borderColor = (isDark ? NSColor(white: 1, alpha: 0.14) : NSColor(white: 0, alpha: 0.10)).cgColor
                    layer?.borderWidth = 0.75
                    contentTintColor = .labelColor
                    attributedTitle = NSAttributedString(string: title, attributes: [
                        .font: NSFont.systemFont(ofSize: 12.5, weight: .semibold),
                        .foregroundColor: NSColor.labelColor,
                    ])
                } else {
                    layer?.backgroundColor = isHovered ? (isDark ? NSColor(white: 1, alpha: 0.05) : NSColor(white: 0, alpha: 0.04)).cgColor : NSColor.clear.cgColor
                    layer?.borderColor = NSColor.clear.cgColor
                    layer?.borderWidth = 0
                    attributedTitle = NSAttributedString(string: title, attributes: [
                        .font: NSFont.systemFont(ofSize: 12.5, weight: .regular),
                        .foregroundColor: NSColor.secondaryLabelColor,
                    ])
                }
            }
        }
    }
}

/// Explorer's 16 pt key codes we route by hand.
enum KeyCode {
    static let returnKey: UInt16 = 36
    static let enter: UInt16 = 76
    static let backspace: UInt16 = 51
    static let forwardDelete: UInt16 = 117
    static let space: UInt16 = 49
    static let escape: UInt16 = 53
    static let left: UInt16 = 123
    static let right: UInt16 = 124
    static let down: UInt16 = 125
    static let up: UInt16 = 126
    static let home: UInt16 = 115
    static let end: UInt16 = 119
    static let pageUp: UInt16 = 116
    static let pageDown: UInt16 = 121
    static let f10: UInt16 = 109
    static let f2: UInt16 = 120
    static let f3: UInt16 = 99
    static let f4: UInt16 = 118
    static let f5: UInt16 = 96
    static let f6: UInt16 = 97
    static let equal: UInt16 = 24
    static let minus: UInt16 = 27
    static let numpadPlus: UInt16 = 69
    static let numpadMinus: UInt16 = 78
    /// Number row 1…8.
    static let digits: [UInt16] = [18, 19, 20, 21, 23, 22, 26, 28]

    /// Where each letter sits on a US keyboard; used only when the layout types no Latin letter.
    private static let qwertyLetters: [UInt16: Character] = [
        0: "a", 11: "b", 8: "c", 2: "d", 14: "e", 3: "f", 5: "g", 4: "h", 34: "i", 38: "j", 40: "k", 37: "l", 46: "m",
        45: "n", 31: "o", 35: "p", 12: "q", 15: "r", 1: "s", 17: "t", 32: "u", 9: "v", 13: "w", 7: "x", 16: "y", 6: "z",
    ]

    /// The letter a shortcut key stands for, lowercased, as the menu bar would read it: the letter the
    /// keyboard layout types (so ⌘C is Copy on Dvorak or AZERTY too). With ⌘ held, `characters` comes
    /// first, which is what "Dvorak – QWERTY ⌘" style layouts change. Layouts without Latin letters
    /// (Russian, Greek…) fall back to the key's US position, as macOS does for their shortcuts.
    static func letter(characters: String?, charactersIgnoringModifiers: String?, command: Bool, keyCode: UInt16) -> Character? {
        let candidates = command ? [characters, charactersIgnoringModifiers] : [charactersIgnoringModifiers]
        for text in candidates {
            guard let text, text.count == 1, let char = text.lowercased().first,
                  char.isASCII, char.isLetter else { continue }
            return char
        }
        let typesLetter = [characters, charactersIgnoringModifiers].contains { text in
            text?.unicodeScalars.contains { CharacterSet.letters.contains($0) } == true
        }
        return typesLetter ? qwertyLetters[keyCode] : nil
    }

    static func letter(of event: NSEvent) -> Character? {
        letter(characters: event.characters, charactersIgnoringModifiers: event.charactersIgnoringModifiers,
               command: event.modifierFlags.contains(.command), keyCode: event.keyCode)
    }
}

func functionKey(_ code: Int) -> String {
    String(Character(UnicodeScalar(UInt16(code))!))
}

/// Shared drag-and-drop rules: same drive moves, other drive copies; ⌥ forces copy, ⌘ forces move.
enum DragDrop {
    /// Types every drop target registers: files, and files promised by another app (Mail, Photos) or by
    /// an Arbor archive view.
    static var draggedTypes: [NSPasteboard.PasteboardType] { [.fileURL] + NSFilePromiseReceiver.readableDraggedTypes.map { NSPasteboard.PasteboardType($0) } }

    static func fileURLs(from info: NSDraggingInfo) -> [URL] {
        info.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
    }

    static func promises(from info: NSDraggingInfo) -> [NSFilePromiseReceiver] {
        info.draggingPasteboard.readObjects(forClasses: [NSFilePromiseReceiver.self], options: nil) as? [NSFilePromiseReceiver] ?? []
    }

    /// The item for dragging `item` out of a view: the file itself, or for an entry inside an archive a
    /// file promise that extracts it where it's dropped (as Explorer does from a zipped folder).
    static func pasteboardWriter(for item: FileItem) -> NSPasteboardWriting? {
        if item.isArchiveEntry { return ArchiveEntryPromiseProvider(item: item) }
        return item.url as NSURL
    }

    /// Folders that a slip of the mouse must never move: the home folder, Trash, drives, and the
    /// standard folders in the home folder. Holding ⌥ (copy) still works.
    static func isProtected(_ url: URL) -> Bool {
        let key = url.lexicalPathKey
        if key == FileManager.homePathKey || url.isTrashFolder || url.isVolumeRoot { return true }
        return protectedFolderKeys.contains(key)
    }

    private static let protectedFolderKeys: Set<String> = {
        let home = FileManager.default.realHomeDirectory
        return Set(["Desktop", "Documents", "Downloads", "Pictures", "Music", "Movies", "Library", "Public", "Applications"]
            .map { home.appendingPathComponent($0).lexicalPathKey }
            + [home.appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs").lexicalPathKey]  // iCloud Drive
            + ["/Applications", "/Library", "/System", "/Users"])
    }()

    /// The answer for one drag over one folder is worked out once: AppKit asks again on every mouse
    /// move, and a drag of thousands of files would otherwise read the disk for each of them each time.
    private static var cached: (sequence: Int, destination: String, operation: NSDragOperation, mask: NSDragOperation)?

    static func operation(for info: NSDraggingInfo, destination: URL) -> NSDragOperation {
        let mask = info.draggingSourceOperationMask
        if let cached, cached.sequence == info.draggingSequenceNumber, cached.destination == destination.path, cached.mask == mask {
            return cached.operation
        }
        let result = computeOperation(for: info, destination: destination, mask: mask)
        cached = (info.draggingSequenceNumber, destination.path, result, mask)
        return result
    }

    private static func computeOperation(for info: NSDraggingInfo, destination: URL, mask: NSDragOperation) -> NSDragOperation {
        let urls = fileURLs(from: info)
        guard !urls.isEmpty else {
            // Promised files (from an archive view or another app) are always copied in.
            return promises(from: info).isEmpty ? [] : .copy
        }
        for url in urls where url.refersToSameFile(as: destination) || destination.isWithin(url) {
            return []
        }
        if mask == .copy { return .copy }
        if urls.contains(where: isProtected) { return [] }
        let allInPlace = urls.allSatisfy { $0.parentFolder.refersToSameFile(as: destination) }
        if allInPlace { return [] }
        if mask == .generic { return .move }
        if sameVolume(urls[0], destination), mask.contains(.move) || mask.contains(.generic) { return .move }
        if mask.contains(.copy) { return .copy }
        return mask.contains(.move) ? .move : []
    }

    private static func sameVolume(_ a: URL, _ b: URL) -> Bool {
        guard let x = (try? a.resourceValues(forKeys: [.volumeIdentifierKey]))?.volumeIdentifier as? NSObject,
              let y = (try? b.resourceValues(forKeys: [.volumeIdentifierKey]))?.volumeIdentifier as? NSObject else { return false }
        return x.isEqual(y)
    }
}

/// Dragging an entry out of an archive view: the entry is extracted where it's dropped (Finder, the
/// Desktop, or another Arbor folder) instead of putting a fake URL on the pasteboard.
final class ArchiveEntryPromiseProvider: NSFilePromiseProvider, NSFilePromiseProviderDelegate {
    private let archive: URL
    private let innerPath: String
    private let name: String
    private static let queue: OperationQueue = {
        let queue = OperationQueue()
        queue.qualityOfService = .userInitiated
        return queue
    }()

    init?(item: FileItem) {
        guard let parsed = ArchiveService.parseEntryURL(item.url) else { return nil }
        archive = parsed.archive
        innerPath = parsed.innerPath
        name = item.name
        super.init()
        fileType = parsed.isDirectory ? UTType.folder.identifier : (item.contentType ?? .data).identifier
        delegate = self
    }

    func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, fileNameForType fileType: String) -> String { name }

    func operationQueue(for filePromiseProvider: NSFilePromiseProvider) -> OperationQueue { Self.queue }

    func filePromiseProvider(_ filePromiseProvider: NSFilePromiseProvider, writePromiseTo url: URL, completionHandler: @escaping (Error?) -> Void) {
        let fm = FileManager.default
        do {
            // An encrypted entry asks for the archive's password (once per archive).
            let staged = try FileOperationService.extractingWithPassword(archive: archive) {
                try ArchiveService.extractEntryToStaging(archive: archive, innerPath: innerPath, in: url.deletingLastPathComponent())
            }
            defer { try? fm.removeItem(at: staged.staging) }
            try fm.moveItem(at: staged.item, to: url)  // fails rather than replacing anything
            completionHandler(nil)
        } catch {
            completionHandler(error)
        }
    }
}
