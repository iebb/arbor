import Foundation

/// The changes made in a Properties window that haven't been written yet. Explorer applies them only
/// on OK or Apply, and Cancel throws them away; nothing here touches the disk.
struct PropertiesDraft: Equatable {
    /// The nine rwx bits the boxes show, or nil when unchanged.
    var permissionBits: Int?
    var locked: Bool?
    var hidden: Bool?

    var isEmpty: Bool { permissionBits == nil && locked == nil && hidden == nil }

    enum Step: Equatable {
        case setLocked(Bool)
        case setHidden(Bool)
        case rename(String)
        case setPermissions(Int)
    }

    /// The order the changes are written in. A locked item can't be renamed or have its permissions or
    /// flags changed, so unlocking comes first and locking comes last.
    func steps(rename newName: String?) -> [Step] {
        var steps: [Step] = []
        if locked == false { steps.append(.setLocked(false)) }
        if let newName { steps.append(.rename(newName)) }
        if let hidden { steps.append(.setHidden(hidden)) }
        if let permissionBits { steps.append(.setPermissions(permissionBits)) }
        if locked == true { steps.append(.setLocked(true)) }
        return steps
    }

    mutating func markDone(_ step: Step) {
        switch step {
        case .setLocked: locked = nil
        case .setHidden: hidden = nil
        case .setPermissions: permissionBits = nil
        case .rename: break
        }
    }

    /// The new mode: the checked rwx bits, with setuid, setgid, sticky (and the file type bits, if any)
    /// kept from `current`. The boxes don't show those bits, so changing a box must never clear them.
    static func mode(keepingSpecialBitsOf current: Int, checked: Int) -> Int {
        (current & ~0o777 & 0o7777) | (checked & 0o777)
    }
}
