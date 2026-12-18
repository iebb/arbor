import Foundation

/// How the right-click menu is laid out.
enum ContextMenuStyle: String, CaseIterable {
    /// One menu; app Services grouped in a single "Services" submenu.
    case grouped
    /// One menu with every Service listed directly, like a Windows 10 menu with many add-ons.
    case classic
    /// Windows 11's short menu, with "Show more options" for the full one.
    case compact

    var title: String {
        switch self {
        case .grouped: return String(localized: "Full menu, Services grouped")
        case .classic: return String(localized: "Full menu, Services listed")
        case .compact: return String(localized: "Short menu with Show more options")
        }
    }
}

/// Pure decisions about the right-click menu, kept apart from AppKit so they can be unit-tested.
enum ContextMenuModel {
    enum ServicePlacement: Equatable { case submenu, inline }

    /// Grouped puts Services in one submenu, classic lists them directly. The compact menu has no
    /// Services; its full menu ("Show more options") groups them.
    static func servicePlacement(for style: ContextMenuStyle) -> ServicePlacement {
        style == .classic ? .inline : .submenu
    }

    /// What one row of a built menu looks like to the compact filter.
    struct Row: Equatable {
        var action: String?
        var identifier: String?
        var isSeparator = false
    }

    /// Commands Windows 11 keeps in its short menu (by action selector name).
    static let compactActions: Set<String> = [
        "openSelection:", "openInNewTab:", "openInNewWindow:", "cut:", "copy:", "paste:", "copyAsPath:",
        "renameSelection:", "moveToTrash:", "showProperties:", "refresh:", "putBackSelection:", "emptyTrash:",
    ]

    /// Submenus the short menu keeps (by menu item identifier).
    static let compactSubmenus: Set<String> = ["openWith", "share", "compressTo", "view", "sortBy", "new"]

    /// Indexes of the rows the compact menu keeps, in order, with no leading, trailing or doubled separators.
    static func compactRows(_ rows: [Row]) -> [Int] {
        var kept: [Int] = []
        var pendingSeparator: Int?
        for (index, row) in rows.enumerated() {
            if row.isSeparator {
                if !kept.isEmpty { pendingSeparator = index }
                continue
            }
            let keep = row.action.map(compactActions.contains) == true || row.identifier.map(compactSubmenus.contains) == true
            guard keep else { continue }
            if let separator = pendingSeparator { kept.append(separator) }
            pendingSeparator = nil
            kept.append(index)
        }
        return kept
    }
}
