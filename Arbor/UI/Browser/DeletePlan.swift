import Foundation

/// What Delete does with its targets, decided from paths alone (no disk access).
enum DeletePlan: Equatable {
    /// Delete on a pinned Quick access entry in the navigation pane: unpin it, keep the folder.
    case unpin(URL)
    /// Some targets are standard folders (Documents, Desktop…): ask before removing them.
    case confirm([URL])
    case proceed

    /// `treeNodeKind`: the kind of the navigation-pane node Delete was pressed on, or nil when the
    /// targets come from the file list or a context menu.
    static func decide(urls: [URL], treeNodeKind: TreeNode.Kind?, isProtected: (URL) -> Bool) -> DeletePlan {
        if treeNodeKind == .pinned, urls.count == 1 { return .unpin(urls[0]) }
        let protected = urls.filter(isProtected)
        return protected.isEmpty ? .proceed : .confirm(protected)
    }
}
