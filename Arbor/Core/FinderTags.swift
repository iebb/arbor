import AppKit

/// Standard macOS Finder tag color indices stored in `com.apple.metadata:_kMDItemUserTags`.
enum FinderTagColor: Int, CaseIterable, Hashable {
    case none = 0
    case gray = 1
    case green = 2
    case purple = 3
    case blue = 4
    case yellow = 5
    case red = 6
    case orange = 7

    /// Standard macOS rainbow display order for menus and pickers.
    static let palette: [FinderTagColor] = [.red, .orange, .yellow, .green, .blue, .purple, .gray]

    var canonicalName: String {
        switch self {
        case .none: return ""
        case .red: return "Red"
        case .orange: return "Orange"
        case .yellow: return "Yellow"
        case .green: return "Green"
        case .blue: return "Blue"
        case .purple: return "Purple"
        case .gray: return "Gray"
        }
    }

    var localizedName: String {
        switch self {
        case .none: return ""
        case .red: return String(localized: "Red")
        case .orange: return String(localized: "Orange")
        case .yellow: return String(localized: "Yellow")
        case .green: return String(localized: "Green")
        case .blue: return String(localized: "Blue")
        case .purple: return String(localized: "Purple")
        case .gray: return String(localized: "Gray")
        }
    }

    var nsColor: NSColor {
        switch self {
        case .none: return .secondaryLabelColor
        case .red: return .systemRed
        case .orange: return .systemOrange
        case .yellow: return .systemYellow
        case .green: return .systemGreen
        case .blue: return .systemBlue
        case .purple: return .systemPurple
        case .gray: return .systemGray
        }
    }

    static func infer(fromName name: String) -> FinderTagColor {
        let lower = name.trimmingCharacters(in: .whitespaces).lowercased()
        for color in palette {
            if lower == color.canonicalName.lowercased() || lower == color.localizedName.lowercased() {
                return color
            }
        }
        if lower == "grey" { return .gray }
        return .none
    }
}

struct FinderTag: Hashable {
    let name: String
    let color: FinderTagColor

    init(name: String, color: FinderTagColor? = nil) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.name = clean
        self.color = color ?? FinderTagColor.infer(fromName: clean)
    }

    var displayName: String {
        if color != .none, name.caseInsensitiveCompare(color.canonicalName) == .orderedSame {
            return color.localizedName
        }
        return name
    }

    var xattrEntry: String {
        color == .none ? name : "\(name)\n\(color.rawValue)"
    }

    static func parseXattrEntry(_ raw: String) -> FinderTag? {
        let parts = raw.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: false)
        guard let first = parts.first else { return nil }
        let name = String(first).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        if parts.count == 2, let code = Int(parts[1]), let color = FinderTagColor(rawValue: code) {
            return FinderTag(name: name, color: color)
        }
        return FinderTag(name: name)
    }
}

/// Reads and writes native macOS Finder tags (`com.apple.metadata:_kMDItemUserTags`)
/// and draws crisp Finder-style color dots.
enum FinderTags {
    private static let xattrName = "com.apple.metadata:_kMDItemUserTags"

    /// One `getxattr` per file. Untagged files (\"no such attribute\") stop there; the slower
    /// `tagNames` lookup is only tried on drives that don't support extended attributes at all.
    static func tags(for url: URL) -> [FinderTag] {
        guard url.isFileURL else { return [] }
        switch readXattrTags(at: url) {
        case .entries(let rawEntries):
            return rawEntries.compactMap(FinderTag.parseXattrEntry)
        case .none:
            return []
        case .unsupported:
            if let names = (try? url.resourceValues(forKeys: [.tagNamesKey]))?.tagNames, !names.isEmpty {
                return names.map { FinderTag(name: $0) }
            }
            return []
        }
    }

    private enum XattrResult {
        case entries([String])
        case none
        case unsupported
    }

    static func setTags(_ tags: [FinderTag], for url: URL) throws {
        guard url.isFileURL else { return }
        // Deduplicate by case-insensitive tag name while preserving order.
        var seen = Set<String>()
        let unique = tags.filter { !$0.name.isEmpty && seen.insert($0.name.lowercased()).inserted }
        let path = url.path
        if unique.isEmpty {
            let rc = removexattr(path, xattrName, 0)
            if rc != 0 && errno != ENOATTR && errno != ENOENT {
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EPERM)
            }
            return
        }
        let entries = unique.map(\.xattrEntry)
        let data = try PropertyListSerialization.data(fromPropertyList: entries, format: .binary, options: 0)
        let rc = data.withUnsafeBytes { bytes in
            setxattr(path, xattrName, bytes.baseAddress, bytes.count, 0, 0)
        }
        if rc != 0 {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EPERM)
        }
    }

    /// Toggles `tag` across `urls`: removes if every item already has it, otherwise adds to those missing it.
    @MainActor
    static func toggle(_ tag: FinderTag, on urls: [URL], window: NSWindow?) {
        guard !urls.isEmpty else { return }
        let current = urls.map { ($0, tags(for: $0)) }
        let allHave = current.allSatisfy { _, list in list.contains { $0.name.caseInsensitiveCompare(tag.name) == .orderedSame } }
        let updates = current.map { url, list -> (url: URL, tags: [FinderTag]) in
            var updated = list
            if allHave {
                updated.removeAll { $0.name.caseInsensitiveCompare(tag.name) == .orderedSame }
            } else if !updated.contains(where: { $0.name.caseInsensitiveCompare(tag.name) == .orderedSame }) {
                updated.append(tag)
            }
            return (url, updated)
        }
        apply(updates, actionName: String(localized: "Edit Tags"), window: window)
    }

    @MainActor
    static func clearTags(on urls: [URL], window: NSWindow?) {
        apply(urls.map { ($0, []) }, actionName: String(localized: "Edit Tags"), window: window)
    }

    /// The tags every list has (compared by name, ignoring case), in the first list's order.
    static func commonTags(_ lists: [[FinderTag]]) -> [FinderTag] {
        guard let first = lists.first else { return [] }
        return first.filter { tag in
            lists.dropFirst().allSatisfy { list in list.contains { $0.name.caseInsensitiveCompare(tag.name) == .orderedSame } }
        }
    }

    /// One item's tags after the Edit Tags dialog, which showed `common` (the tags all selected items
    /// share) and came back as `edited`. Only the difference is applied: tags taken out of the common
    /// set are removed, new ones are added, and the item's other tags and colours are kept.
    static func updatedTags(current: [FinderTag], common: [FinderTag], edited: [FinderTag]) -> [FinderTag] {
        let keptNames = Set(edited.map { $0.name.lowercased() })
        let removed = Set(common.map { $0.name.lowercased() }).subtracting(keptNames)
        var result = current.filter { !removed.contains($0.name.lowercased()) }
        for tag in edited where !result.contains(where: { $0.name.caseInsensitiveCompare(tag.name) == .orderedSame }) {
            result.append(tag)
        }
        return result
    }

    /// Writes new tag lists and registers Undo, which puts every item's previous tags back.
    @MainActor
    static func apply(_ updates: [(url: URL, tags: [FinderTag])], actionName: String, window: NSWindow?) {
        guard !updates.isEmpty else { return }
        var previous: [(url: URL, tags: [FinderTag])] = []
        var failed: Error?
        for update in updates {
            let before = tags(for: update.url)
            do {
                try setTags(update.tags, for: update.url)
                previous.append((update.url, before))
            } catch {
                if failed == nil { failed = error }
            }
        }
        if !previous.isEmpty {
            let undoManager = FileOperationService.shared.undoManager
            undoManager.registerUndo(withTarget: FileOperationService.shared) { _ in
                apply(previous, actionName: actionName, window: window)
            }
            undoManager.setActionName(actionName)
        }
        notifyChanged(updates.map(\.url))
        if let failed { FileOperationService.shared.present(failed, window: window) }
    }

    static func notifyChanged(_ urls: [URL]) {
        let folders = Array(Set(urls.map { $0.parentFolder.pathKey })).map { URL(fileURLWithPath: $0, isDirectory: true) }
        NotificationCenter.default.post(name: .arborFoldersChanged, object: nil, userInfo: ["folders": folders])
    }

    private static func readXattrTags(at url: URL) -> XattrResult {
        let path = url.path
        let size = getxattr(path, xattrName, nil, 0, 0, 0)
        if size < 0 { return errno == ENOTSUP ? .unsupported : .none }
        guard size > 0 else { return .none }
        var data = Data(count: size)
        let read = data.withUnsafeMutableBytes { buf in
            getxattr(path, xattrName, buf.baseAddress, size, 0, 0)
        }
        guard read > 0,
              let entries = (try? PropertyListSerialization.propertyList(from: data.prefix(read), options: [], format: nil)) as? [String]
        else { return .none }
        return .entries(entries)
    }

    // MARK: - Color Dot Rendering

    /// Single filled circle dot for tag menus and detail rows.
    static func dotImage(for color: FinderTagColor, diameter: CGFloat = 10) -> NSImage {
        let size = NSSize(width: diameter + 2, height: diameter + 2)
        return NSImage(size: size, flipped: false) { rect in
            let inset = rect.insetBy(dx: 1, dy: 1)
            let path = NSBezierPath(ovalIn: inset)
            color.nsColor.setFill()
            path.fill()
            NSColor.black.withAlphaComponent(0.16).setStroke()
            path.lineWidth = 0.6
            path.stroke()
            return true
        }
    }

    /// Up to `maxCount` Finder-style overlapping color dots for list and icon rows.
    static func dotsImage(for tags: [FinderTag], diameter: CGFloat = 8, maxCount: Int = 3) -> NSImage? {
        guard !tags.isEmpty else { return nil }
        let shown = Array(tags.prefix(maxCount))
        let step = diameter * 0.68
        let totalWidth = diameter + step * CGFloat(shown.count - 1) + 2
        let size = NSSize(width: totalWidth, height: diameter + 2)
        return NSImage(size: size, flipped: false) { _ in
            for (index, tag) in shown.enumerated() {
                let x = 1 + CGFloat(index) * step
                let dotRect = NSRect(x: x, y: 1, width: diameter, height: diameter)
                if index > 0 {
                    // Subtle separation ring so overlapping dots read crisply like Finder.
                    NSColor.controlBackgroundColor.setFill()
                    NSBezierPath(ovalIn: dotRect.insetBy(dx: -0.9, dy: -0.9)).fill()
                }
                let path = NSBezierPath(ovalIn: dotRect)
                tag.color.nsColor.setFill()
                path.fill()
                NSColor.black.withAlphaComponent(0.16).setStroke()
                path.lineWidth = 0.5
                path.stroke()
            }
            return true
        }
    }
}
