import AppKit

/// What a folder view needs to know to draw items the Explorer way.
struct PresentationContext {
    var showExtensions: Bool
    var cutPaths: Set<String>
    var isSearch: Bool
    var viewMode: ViewMode
    var sort: SortOrder
    var groupBy: GroupKey = .none
    var display = DisplayOptions()

    func isDimmed(_ item: FileItem) -> Bool {
        item.isHidden || (!cutPaths.isEmpty && cutPaths.contains(item.url.lexicalPathKey))
    }
}

/// Folder Options that change how items look and respond to the mouse.
struct DisplayOptions: Equatable {
    var singleClickToOpen = false
    var underlineOnlyOnHover = true
    var checkBoxes = false
    var compact = false
    var popUpDescriptions = true
    var folderTipSize = true
    var alwaysShowIcons = false
    var fileIconOnThumbnails = true

    static var current: DisplayOptions {
        let prefs = Preferences.shared
        return DisplayOptions(
            singleClickToOpen: prefs[.singleClickToOpen],
            underlineOnlyOnHover: prefs[.underlineOnlyOnHover],
            checkBoxes: prefs[.itemCheckBoxes],
            compact: prefs[.compactView],
            popUpDescriptions: prefs[.popUpDescriptions],
            folderTipSize: prefs[.folderTipSize],
            alwaysShowIcons: prefs[.alwaysShowIcons],
            fileIconOnThumbnails: prefs[.fileIconOnThumbnails]
        )
    }

    /// Single-click mode underlines titles, always or only under the pointer.
    func underlines(hovered: Bool) -> Bool {
        singleClickToOpen && (!underlineOnlyOnHover || hovered)
    }

    /// Check boxes show on selected items and the item under the pointer, like Explorer.
    func showsCheckBox(selected: Bool, hovered: Bool) -> Bool {
        checkBoxes && (selected || hovered)
    }

    func toolTip(for item: FileItem) -> String? {
        popUpDescriptions ? ItemToolTip.text(for: item, includeFolderSize: folderTipSize) : nil
    }
}

/// The text of Explorer's item pop-ups ("Type / Size / Date modified", or a folder's contents).
enum ItemToolTip {
    static func text(for item: FileItem, includeFolderSize: Bool) -> String {
        guard let folder = item.folderURL else {
            return [String(localized: "Type: \(item.kind)"), String(localized: "Size: \(Format.bytes(item.size ?? 0))"), String(localized: "Date modified: \(Format.date(item.modified))")].joined(separator: "\n")
        }
        var lines = [String(localized: "Date created: \(Format.date(item.created))")]
        // The tip is built on the main thread as the pointer rests. On a network drive every file
        // read is a round trip (and a dead share never answers), so only the date is shown there.
        let volumes = VolumeService.mountedVolumes()
        if VolumeService.volume(containing: folder, in: volumes)?.isNetwork == true {
            return lines.joined(separator: "\n")
        }
        if DirectoryLoader.isUnreadable(folder) {
            lines.append(String(localized: "Arbor isn't allowed to read this folder"))
            return lines.joined(separator: "\n")
        }
        if includeFolderSize, let size = folderSize(folder) {
            lines.append(size.complete ? String(localized: "Size: \(Format.bytes(size.bytes))") : String(localized: "Size: more than \(Format.bytes(size.bytes))"))
        }
        let children = firstEntries(of: folder, limit: 64)
        if children.isEmpty {
            lines.append(String(localized: "Empty folder"))
        } else {
            let byName: ((String, Bool), (String, Bool)) -> Bool = { $0.0.localizedStandardCompare($1.0) == .orderedAscending }
            let folders = children.filter(\.1).sorted(by: byName).map(\.0)
            let files = children.filter { !$0.1 }.sorted(by: byName).map(\.0)
            if !folders.isEmpty { lines.append(String(localized: "Folders: \(summary(folders))")) }
            if !files.isEmpty { lines.append(String(localized: "Files: \(summary(files))")) }
        }
        return lines.joined(separator: "\n")
    }

    /// Up to `limit` visible entries (name, is folder), read straight from the directory without a
    /// file lookup per entry, so a folder of 50,000 files costs the same as one of 50.
    static func firstEntries(of folder: URL, limit: Int) -> [(String, Bool)] {
        guard let dir = opendir(folder.path) else { return [] }
        defer { closedir(dir) }
        var result: [(String, Bool)] = []
        while result.count < limit, let entry = readdir(dir) {
            let name = withUnsafeBytes(of: entry.pointee.d_name) { raw in
                String(decoding: raw.prefix(Int(entry.pointee.d_namlen)), as: UTF8.self)
            }
            if name.hasPrefix(".") { continue }
            result.append((name, entry.pointee.d_type == DT_DIR))
        }
        return result
    }

    private static func summary(_ names: [String]) -> String {
        names.count > 4 ? names.prefix(4).joined(separator: ", ") + ", …" : names.joined(separator: ", ")
    }

    /// Adds up a folder's size, giving up after a short time so the pop-up never stalls.
    static func folderSize(_ url: URL, budget: TimeInterval = 0.25) -> (bytes: Int64, complete: Bool)? {
        let started = Date()
        var total: Int64 = 0
        guard let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey], options: [], errorHandler: { _, _ in true }) else { return nil }
        while let child = enumerator.nextObject() as? URL {
            total += Int64((try? child.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0)
            if Date().timeIntervalSince(started) > budget { return (total, false) }
        }
        return (total, true)
    }
}

/// Supplies a view's tool tip only when it's about to be shown (folder tips are costly to build).
final class LazyToolTip: NSObject, NSViewToolTipOwner {
    var provider: (() -> String?)?

    func view(_ view: NSView, stringForToolTip tag: NSView.ToolTipTag, point: NSPoint, userData data: UnsafeMutableRawPointer?) -> String {
        provider?() ?? ""
    }

    func install(on view: NSView) {
        view.removeAllToolTips()
        if provider != nil { view.addToolTip(view.bounds, owner: self, userData: nil) }
    }
}

/// An item title, underlined in single-click mode (always plain text attributes, so underline never sticks).
func itemTitle(_ text: String, underline: Bool, font: NSFont, alignment: NSTextAlignment = .left, lineBreak: NSLineBreakMode = .byTruncatingTail) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    style.alignment = alignment
    style.lineBreakMode = lineBreak
    var attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.labelColor, .paragraphStyle: style]
    if underline { attributes[.underlineStyle] = NSUnderlineStyle.single.rawValue }
    return NSAttributedString(string: text, attributes: attributes)
}

/// Hover-to-select for single-click mode ("point to select"): selects the item under the pointer after a pause.
final class PointToSelect {
    private var pending: DispatchWorkItem?

    func schedule(_ action: @escaping () -> Void) {
        cancel()
        let work = DispatchWorkItem {
            guard NSEvent.pressedMouseButtons == 0 else { return }
            action()
        }
        pending = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }

    func cancel() {
        pending?.cancel()
        pending = nil
    }
}

/// Explorer's Home / End / Page Up / Page Down, with Shift extending the selection from its anchor.
/// Works on positions 0..<count in display order; each view maps them to its rows or cells.
enum SelectionMove: Equatable {
    case first, last
    /// `page` is how many items fit on screen.
    case pageUp(page: Int), pageDown(page: Int)

    /// The new selection (a contiguous range of positions), the item to scroll to, and the anchor
    /// for the next Shift move. Nil when there's nothing to select.
    ///
    /// `anchor` and `focus` come from the previous move and are nil after any other selection change
    /// (a click, the arrow keys, Select All, another folder), so a move then starts from the selection.
    /// Page moves go from `focus`, the item the last move ended on, as Explorer's do.
    func apply(count: Int, selected: [Int], anchor: Int?, focus: Int? = nil, extend: Bool) -> (selection: ClosedRange<Int>, focus: Int, anchor: Int)? {
        guard count > 0 else { return nil }
        let sorted = selected.filter { (0..<count).contains($0) }.sorted()
        let current = focus.flatMap { (0..<count).contains($0) ? $0 : nil }
        let target: Int
        switch self {
        case .first: target = 0
        case .last: target = count - 1
        case .pageDown(let page): target = min(count - 1, (current ?? sorted.last ?? -1) + max(page - 1, 1))
        case .pageUp(let page): target = max(0, (current ?? sorted.first ?? count) - max(page - 1, 1))
        }
        guard extend else { return (target...target, target, target) }
        let start = anchor.flatMap { (0..<count).contains($0) ? $0 : nil } ?? sorted.first ?? target
        return (min(start, target)...max(start, target), target, start)
    }
}

/// A view of a folder's items (Details table or icon grid). The browser talks to both the same way.
protocol ItemPresenter: NSViewController {
    var delegate: ItemPresenterDelegate? { get set }
    var selectedItems: [FileItem] { get }
    var containsFirstResponder: Bool { get }
    /// The view to forward keystrokes to (e.g. arrow keys while Quick Look is open).
    var keyView: NSView { get }

    func show(items: [FileItem], context: PresentationContext, scrollToTop: Bool)
    func updateDecorations(_ context: PresentationContext)
    func select(_ urls: Set<URL>, scroll: Bool)
    func selectAllItems()
    func selectNoItems()
    func invertSelection()
    func selectEdge(last: Bool)
    /// Home / End / Page Up / Page Down (Shift extends).
    func moveSelection(_ move: SelectionMove, extend: Bool)
    /// Where the first selected item is drawn, in `view`'s coordinates (for Shift+F10's menu).
    func selectionRect() -> NSRect?
    func beginRename(_ url: URL)
    func focusContent()
}

protocol ItemPresenterDelegate: AnyObject {
    func presenterSelectionDidChange(_ presenter: ItemPresenter)
    func presenter(_ presenter: ItemPresenter, open items: [FileItem])
    func presenter(_ presenter: ItemPresenter, openInNewTab items: [FileItem])
    /// ⌥-double-click on a folder: open it in the app pinned first for folders.
    func presenter(_ presenter: ItemPresenter, openWithPinnedApp folder: FileItem)
    func presenter(_ presenter: ItemPresenter, menuFor items: [FileItem]) -> NSMenu?
    /// Returns true when the rename succeeded.
    func presenter(_ presenter: ItemPresenter, rename item: FileItem, to newName: String) -> Bool
    func presenter(_ presenter: ItemPresenter, didChangeSort sort: SortOrder)
    func presenter(_ presenter: ItemPresenter, dropOperationFor info: NSDraggingInfo, onto folder: FileItem?) -> NSDragOperation
    func presenter(_ presenter: ItemPresenter, acceptDrop info: NSDraggingInfo, onto folder: FileItem?) -> Bool
}

extension ItemPresenter {
    /// Keys to look `urls` up among the listed items by `rowKey`. Each URL gives its path as written
    /// and as standardized (`/private/tmp` → `/tmp`), so items are matched without asking the disk per item.
    func pathKeys(_ urls: Set<URL>) -> Set<String> { Set(urls.flatMap { [$0.lexicalPathKey, $0.pathKey] }) }

    /// What `pathKeys` is matched against: computed without the disk, as it runs for every listed item.
    func rowKey(_ item: FileItem) -> String { item.url.lexicalPathKey }

    /// Whether a listed item is `url`, matched as `pathKeys` and `rowKey` are.
    func matcher(for url: URL) -> (FileItem) -> Bool {
        let keys = pathKeys([url])
        return { keys.contains($0.url.lexicalPathKey) }  // as `rowKey`
    }
}

/// Selects the editable part of a name (without the extension), like Explorer's rename.
func selectBaseName(in field: NSTextField, item: FileItem, displayed: String) {
    guard let editor = field.currentEditor() else { return }
    let ns = displayed as NSString
    var length = ns.length
    if !item.isFolder, !ns.pathExtension.isEmpty, !ns.deletingPathExtension.isEmpty {
        length = (ns.deletingPathExtension as NSString).length
    }
    editor.selectedRange = NSRange(location: 0, length: length)
}

/// Hosts whichever content view is active and shows "This folder is empty." style messages.
final class ContentHostViewController: NSViewController {
    private(set) var current: NSViewController?
    private let messageLabel = PassthroughLabel(labelWithString: "")
    private let messageButton = ClosureButton(title: "") {}

    var message: String? { messageLabel.isHidden ? nil : messageLabel.stringValue }

    override func loadView() {
        let root = NSView(frame: NSRect(x: 0, y: 0, width: 700, height: 500))
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.textColor = .secondaryLabelColor
        messageLabel.font = .systemFont(ofSize: 13)
        messageLabel.alignment = .center
        messageLabel.lineBreakMode = .byWordWrapping
        messageLabel.maximumNumberOfLines = 10
        messageLabel.cell?.truncatesLastVisibleLine = true
        // A long message wraps; it must never widen the window (whose size is then saved).
        messageLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        messageLabel.isHidden = true
        root.addSubview(messageLabel)
        messageButton.translatesAutoresizingMaskIntoConstraints = false
        messageButton.isHidden = true
        root.addSubview(messageButton)
        NSLayoutConstraint.activate([
            messageLabel.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            messageLabel.topAnchor.constraint(equalTo: root.topAnchor, constant: 64),
            messageLabel.widthAnchor.constraint(lessThanOrEqualTo: root.widthAnchor, constant: -60),
            messageButton.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            messageButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 16),
        ])
        view = root
    }

    override func viewDidLayout() {
        super.viewDidLayout()
        let width = min(max(view.bounds.width - 60, 100), 560)
        if messageLabel.preferredMaxLayoutWidth != width { messageLabel.preferredMaxLayoutWidth = width }
    }

    func show(_ controller: NSViewController) {
        guard controller !== current else { return }
        current?.view.removeFromSuperview()
        current?.removeFromParent()
        addChild(controller)
        controller.view.frame = view.bounds
        controller.view.autoresizingMask = [.width, .height]
        view.addSubview(controller.view, positioned: .below, relativeTo: messageLabel)
        current = controller
    }

    /// Shows `text` over the content (nil: nothing), with a button below it when there's something to do.
    func setMessage(_ text: String?, button: (title: String, action: () -> Void)? = nil) {
        messageLabel.stringValue = text ?? ""
        messageLabel.isHidden = text == nil
        messageButton.title = button?.title ?? ""
        messageButton.handler = button?.action
        messageButton.isHidden = text == nil || button == nil
    }
}
