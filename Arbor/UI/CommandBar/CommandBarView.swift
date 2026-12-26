import AppKit

/// Optional Windows Explorer–style menu bar displayed directly under the window title bar (off by default).
final class InWindowMenuBarView: NSView {
    private let stack = NSStackView()
    private var entries: [(title: String, build: () -> NSMenu)] = []

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        entries = MainMenu.inWindowMenus()
        stack.orientation = .horizontal
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        for (index, entry) in entries.enumerated() {
            let button = HoverButton(symbol: "", title: entry.title, toolTip: entry.title, height: 22, target: self, action: #selector(menuButtonClicked(_:)))
            button.font = .systemFont(ofSize: 12.5)
            button.tag = index
            stack.addArrangedSubview(button)
        }
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -10),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func menuButtonClicked(_ sender: HoverButton) {
        guard entries.indices.contains(sender.tag) else { return }
        let menu = entries[sender.tag].build()
        menu.autoenablesItems = true
        sender.popUp(menu)
    }
}

/// The things the command bar needs to know to enable its buttons.
struct CommandState {
    var canCreate = false
    var canCut = false
    var canCopy = false
    var canPaste = false
    var canRename = false
    var canShare = false
    var canDelete = false
    var previewVisible = false
    var detailsVisible = false
}

protocol CommandBarDelegate: AnyObject {
    func commandBarNewMenu() -> NSMenu
    func commandBarSortMenu() -> NSMenu
    func commandBarViewMenu() -> NSMenu
    /// `hidden`: the commands without a button at this width, listed first in the menu.
    func commandBarMoreMenu(including hidden: [CommandBarItem]) -> NSMenu
    func commandBarCut()
    func commandBarCopy()
    func commandBarPaste()
    func commandBarRename()
    func commandBarShare(from button: NSButton)
    func commandBarDelete()
    func commandBarTogglePreview()
    func commandBarToggleDetails()
}

/// The command bar's buttons, in order (⋯ is always there, after View).
enum CommandBarItem: CaseIterable {
    case new, cut, copy, paste, rename, share, delete, sort, view, preview, details

    static let editing: [CommandBarItem] = [.cut, .copy, .paste, .rename, .share, .delete]
    static let layout: [CommandBarItem] = [.sort, .view]
    static let panes: [CommandBarItem] = [.preview, .details]
}

/// Which buttons fit in the command bar, and which of them show their name. As in Explorer, names go
/// first when space runs out, then whole buttons move into the ⋯ menu.
struct CommandBarPlan: Equatable {
    var untitled: Set<CommandBarItem> = []
    var hidden: Set<CommandBarItem> = []

    static let spacing: CGFloat = 2
    static let separatorWidth: CGFloat = 11
    /// The margins at both ends and the smallest gap before Preview and Details.
    static let margins: CGFloat = 10 + 8 + 10

    /// `titled` and `iconOnly` are the button widths with and without the name; `more` is ⋯'s width.
    static func fitting(_ width: CGFloat, titled: [CommandBarItem: CGFloat], iconOnly: [CommandBarItem: CGFloat], more: CGFloat) -> CommandBarPlan {
        var plan = CommandBarPlan()
        func fits() -> Bool { plan.width(titled: titled, iconOnly: iconOnly, more: more) <= width }
        for group in [CommandBarItem.panes, CommandBarItem.layout, [.new]] {
            if fits() { return plan }
            plan.untitled.formUnion(group)
        }
        for item in [CommandBarItem.details, .preview, .share, .rename, .sort, .view, .delete, .paste, .copy, .cut] {
            if fits() { return plan }
            plan.hidden.insert(item)
        }
        return plan
    }

    func width(titled: [CommandBarItem: CGFloat], iconOnly: [CommandBarItem: CGFloat], more: CGFloat) -> CGFloat {
        func row(_ widths: [CGFloat]) -> CGFloat { widths.reduce(0, +) + Self.spacing * CGFloat(max(widths.count - 1, 0)) }
        func widths(_ items: [CommandBarItem]) -> [CGFloat] {
            items.filter { !hidden.contains($0) }.map { (untitled.contains($0) ? iconOnly[$0] : titled[$0]) ?? 0 }
        }
        var left = widths([.new]) + [Self.separatorWidth]
        for group in [CommandBarItem.editing, CommandBarItem.layout] where !isHidden(group) {
            left += widths(group) + [Self.separatorWidth]
        }
        return row(left + [more]) + row(widths(CommandBarItem.panes)) + Self.margins
    }

    func isHidden(_ group: [CommandBarItem]) -> Bool { group.allSatisfy(hidden.contains) }
}

/// Explorer's command bar: New ▾ | Cut Copy Paste Rename Share Delete | Sort ▾ View ▾ ⋯ … Preview.
final class CommandBarView: NSView {
    weak var delegate: CommandBarDelegate?

    private lazy var newButton = HoverButton(symbol: "plus.circle.fill", title: String(localized: "New") + " ▾", toolTip: String(localized: "Create a new item"), target: self, action: #selector(newPressed(_:)))
    private lazy var cutButton = HoverButton(symbol: "scissors", toolTip: String(localized: "Cut (⌘X)"), target: self, action: #selector(cutPressed))
    private lazy var copyButton = HoverButton(symbol: "doc.on.doc", toolTip: String(localized: "Copy (⌘C)"), target: self, action: #selector(copyPressed))
    private lazy var pasteButton = HoverButton(symbol: "doc.on.clipboard", toolTip: String(localized: "Paste (⌘V)"), target: self, action: #selector(pastePressed))
    private lazy var renameButton = HoverButton(symbol: "character.cursor.ibeam", toolTip: String(localized: "Rename (F2)"), target: self, action: #selector(renamePressed))
    private lazy var shareButton = HoverButton(symbol: "square.and.arrow.up", toolTip: String(localized: "Share"), target: self, action: #selector(sharePressed(_:)))
    private lazy var deleteButton = HoverButton(symbol: "trash", toolTip: String(localized: "Delete (Del or ⌘⌫)"), target: self, action: #selector(deletePressed))
    private lazy var sortButton = HoverButton(symbol: "arrow.up.arrow.down", title: String(localized: "Sort") + " ▾", toolTip: String(localized: "Sort items"), target: self, action: #selector(sortPressed(_:)))
    private lazy var viewButton = HoverButton(symbol: "square.grid.2x2", title: String(localized: "View") + " ▾", toolTip: String(localized: "Change the layout"), target: self, action: #selector(viewPressed(_:)))
    private lazy var moreButton = HoverButton(symbol: "ellipsis", toolTip: String(localized: "See more"), target: self, action: #selector(morePressed(_:)))
    private lazy var previewButton = HoverButton(symbol: "sidebar.right", title: String(localized: "Preview"), toolTip: String(localized: "Preview pane (⌥P)"), target: self, action: #selector(previewPressed))
    private lazy var detailsButton = HoverButton(symbol: "info.circle", title: String(localized: "Details"), toolTip: String(localized: "Details pane (⌥⇧P)"), target: self, action: #selector(detailsPressed))

    private lazy var buttons: [CommandBarItem: HoverButton] = [
        .new: newButton, .cut: cutButton, .copy: copyButton, .paste: pasteButton, .rename: renameButton, .share: shareButton,
        .delete: deleteButton, .sort: sortButton, .view: viewButton, .preview: previewButton, .details: detailsButton,
    ]
    private lazy var editingSeparator = separator()
    private lazy var layoutSeparator = separator()
    private var measured: (titled: [CommandBarItem: CGFloat], iconOnly: [CommandBarItem: CGFloat], more: CGFloat)?
    private(set) var plan = CommandBarPlan()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        newButton.contentTintColor = .controlAccentColor
        let left = NSStackView(views: [
            newButton, separator(),
            cutButton, copyButton, pasteButton, renameButton, shareButton, deleteButton, editingSeparator,
            sortButton, viewButton, layoutSeparator,
            moreButton,
        ])
        left.orientation = .horizontal
        left.spacing = 2
        left.translatesAutoresizingMaskIntoConstraints = false
        previewButton.setButtonType(.pushOnPushOff)
        detailsButton.setButtonType(.pushOnPushOff)
        let right = NSStackView(views: [previewButton, detailsButton])
        right.orientation = .horizontal
        right.spacing = 2
        right.translatesAutoresizingMaskIntoConstraints = false
        addSubview(left)
        addSubview(right)
        // `fitButtons` keeps the two apart; a required gap would set a minimum width for the window.
        let gap = right.leadingAnchor.constraint(greaterThanOrEqualTo: left.trailingAnchor, constant: 8)
        gap.priority = .defaultLow
        NSLayoutConstraint.activate([
            left.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            left.centerYAnchor.constraint(equalTo: centerYAnchor),
            right.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            right.centerYAnchor.constraint(equalTo: centerYAnchor),
            gap,
        ])
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        fitButtons()
    }

    /// Shows the buttons and names that fit the bar's width; the rest are in the ⋯ menu.
    private func fitButtons() {
        guard bounds.width > 0 else { return }
        let widths = measured ?? measure()
        measured = widths
        let new = CommandBarPlan.fitting(bounds.width, titled: widths.titled, iconOnly: widths.iconOnly, more: widths.more)
        guard new != plan else { return }
        plan = new
        for (item, button) in buttons {
            button.showsTitle = !new.untitled.contains(item)
            button.isHidden = new.hidden.contains(item)
        }
        editingSeparator.isHidden = new.isHidden(CommandBarItem.editing)
        layoutSeparator.isHidden = new.isHidden(CommandBarItem.layout)
    }

    private func measure() -> (titled: [CommandBarItem: CGFloat], iconOnly: [CommandBarItem: CGFloat], more: CGFloat) {
        func width(_ button: HoverButton) -> CGFloat { max(30, ceil(button.intrinsicContentSize.width)) }
        var titled: [CommandBarItem: CGFloat] = [:]
        var iconOnly: [CommandBarItem: CGFloat] = [:]
        for (item, button) in buttons {
            titled[item] = width(button)
            button.showsTitle = false
            iconOnly[item] = width(button)
            button.showsTitle = true
        }
        return (titled, iconOnly, width(moreButton))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func separator() -> NSView {
        let box = NSBox()
        box.boxType = .separator
        box.translatesAutoresizingMaskIntoConstraints = false
        box.widthAnchor.constraint(equalToConstant: 1).isActive = true
        box.heightAnchor.constraint(equalToConstant: 20).isActive = true
        let wrapper = NSView()
        wrapper.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(box)
        NSLayoutConstraint.activate([
            wrapper.widthAnchor.constraint(equalToConstant: 11),
            wrapper.heightAnchor.constraint(equalToConstant: 28),
            box.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor),
            box.centerYAnchor.constraint(equalTo: wrapper.centerYAnchor),
        ])
        return wrapper
    }

    func update(_ state: CommandState) {
        newButton.isEnabled = state.canCreate
        cutButton.isEnabled = state.canCut
        copyButton.isEnabled = state.canCopy
        pasteButton.isEnabled = state.canPaste
        renameButton.isEnabled = state.canRename
        shareButton.isEnabled = state.canShare
        deleteButton.isEnabled = state.canDelete
        previewButton.state = state.previewVisible ? .on : .off
        detailsButton.state = state.detailsVisible ? .on : .off
    }

    @objc private func newPressed(_ sender: HoverButton) { if let menu = delegate?.commandBarNewMenu() { sender.popUp(menu) } }
    @objc private func sortPressed(_ sender: HoverButton) { if let menu = delegate?.commandBarSortMenu() { sender.popUp(menu) } }
    @objc private func viewPressed(_ sender: HoverButton) { if let menu = delegate?.commandBarViewMenu() { sender.popUp(menu) } }
    @objc private func morePressed(_ sender: HoverButton) { if let menu = delegate?.commandBarMoreMenu(including: CommandBarItem.allCases.filter(plan.hidden.contains)) { sender.popUp(menu) } }
    @objc private func cutPressed() { delegate?.commandBarCut() }
    @objc private func copyPressed() { delegate?.commandBarCopy() }
    @objc private func pastePressed() { delegate?.commandBarPaste() }
    @objc private func renamePressed() { delegate?.commandBarRename() }
    @objc private func sharePressed(_ sender: NSButton) { delegate?.commandBarShare(from: sender) }
    @objc private func deletePressed() { delegate?.commandBarDelete() }
    @objc private func previewPressed() { delegate?.commandBarTogglePreview() }
    @objc private func detailsPressed() { delegate?.commandBarToggleDetails() }
}

/// Bottom status bar: "24 items | 3 items selected 1.20 MB" and the Details / Large icons toggles.
final class StatusBarView: NSView {
    var onViewModeSelected: ((ViewMode) -> Void)?
    private let label = NSTextField.label("", size: 11.5, color: .secondaryLabelColor)
    private let spinner = NSProgressIndicator()
    private lazy var detailsButton = HoverButton(symbol: "list.bullet.rectangle", toolTip: String(localized: "Details (⌃⇧6)"), height: 20, target: self, action: #selector(detailsPressed))
    private lazy var iconsButton = HoverButton(symbol: "square.grid.2x2", toolTip: String(localized: "Large icons (⌃⇧2)"), height: 20, target: self, action: #selector(iconsPressed))

    var viewMode: ViewMode = .details {
        didSet {
            detailsButton.state = viewMode == .details ? .on : .off
            iconsButton.state = viewMode == .largeIcons ? .on : .off
        }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        spinner.style = .spinning
        spinner.controlSize = .small
        spinner.isDisplayedWhenStopped = false
        spinner.translatesAutoresizingMaskIntoConstraints = false
        for button in [detailsButton, iconsButton] {
            button.setButtonType(.pushOnPushOff)
            button.image = button.image?.withSymbolConfiguration(.init(pointSize: 11, weight: .regular))
        }
        [label, spinner, detailsButton, iconsButton].forEach(addSubview)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            label.centerYAnchor.constraint(equalTo: centerYAnchor),
            spinner.leadingAnchor.constraint(equalTo: label.trailingAnchor, constant: 8),
            spinner.centerYAnchor.constraint(equalTo: centerYAnchor),
            iconsButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            iconsButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            detailsButton.trailingAnchor.constraint(equalTo: iconsButton.leadingAnchor, constant: -2),
            detailsButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            label.trailingAnchor.constraint(lessThanOrEqualTo: detailsButton.leadingAnchor, constant: -40),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func update(itemCount: Int, selectedCount: Int, selectedSize: Int64?) {
        var text = Format.items(itemCount)
        if selectedCount > 0 {
            text += "   |   " + (selectedCount == 1 ? String(localized: "1 item selected") : String(localized: "\(selectedCount) items selected"))
            if let selectedSize { text += "  \(Format.bytes(selectedSize))" }
        }
        label.stringValue = text
    }

    func setBusy(_ busy: Bool) {
        busy ? spinner.startAnimation(nil) : spinner.stopAnimation(nil)
    }

    @objc private func detailsPressed() { onViewModeSelected?(.details); viewMode = .details }
    @objc private func iconsPressed() { onViewModeSelected?(.largeIcons); viewMode = .largeIcons }
}
