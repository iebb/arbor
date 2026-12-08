import Foundation

/// Works out the file operations for a copy or move, the Explorer way:
/// - pasting into the same folder makes "name - Copy";
/// - file name clashes are collected and asked about together at the end (Explorer's "Replace or
///   Skip Files"), each answered with Replace, Skip or Keep both;
/// - a folder name clash asks whether to **merge** the folders, and merging walks both trees,
///   asking again only for files that clash inside them.
///
/// The questions are asked through closures, so the planner itself is pure and unit-tested.
struct TransferPlanner {
    enum FileChoice { case replace, skip, keepBoth }
    enum FolderChoice { case merge, skip, keepBoth, cancel }

    struct Conflict {
        let name: String
        let destinationFolder: URL
        /// How many clashes of this kind are still to come (including this one), for "Do this for all".
        let remaining: Int
    }

    /// A file that already exists at the destination.
    struct FileConflict {
        let source: URL
        let destination: URL
        var name: String { destination.lastPathComponent }
    }

    enum Failure: Error, Equatable {
        case intoItself(name: String)
        case cancelled
    }

    /// Answers every file clash at once (one choice per conflict, in order), or nil to cancel.
    var resolveFiles: ([FileConflict]) -> [FileChoice]?
    var askAboutFolder: (Conflict) -> (FolderChoice, applyToAll: Bool)
    var fileManager = FileManager.default
    /// Names to give top-level items at the destination, keyed by source `pathKey` (Put Back restores
    /// the original name of an item the Trash renamed). Unlisted items keep their own name.
    var destinationNames: [String: String] = [:]

    private func targetName(for source: URL, topLevel: Bool) -> String {
        (topLevel ? destinationNames[source.pathKey] : nil) ?? source.lastPathComponent
    }

    private struct State {
        var folderChoice: FolderChoice?
        var folderConflictsLeft = 0
    }

    /// A planned step, or a placeholder for a file clash that's decided after planning.
    private enum Step {
        case op(FileOp)
        case conflict(Int)
    }

    private struct PendingConflict {
        let conflict: FileConflict
        let move: Bool
        /// Where Keep both puts it ("report (2).txt"), reserved while planning.
        let keepBothURL: URL
    }

    func plan(sources: [URL], into folder: URL, move: Bool) -> Result<[FileOp], Failure> {
        // Compare files, not path strings: "~/documents" and "~/Documents" are the same folder on a
        // case-insensitive volume, and treating them as different would let Replace trash the source.
        for source in sources where source.refersToSameFile(as: folder) || folder.isWithin(source) {
            return .failure(.intoItself(name: source.lastPathComponent))
        }
        var state = State()
        for source in sources where !source.parentFolder.refersToSameFile(as: folder) {
            let destination = folder.appendingPathComponent(targetName(for: source, topLevel: true))
            guard exists(destination) else { continue }
            if isMergeableFolder(source) && isMergeableFolder(destination) {
                state.folderConflictsLeft += 1
            }
        }
        var steps: [Step] = []
        var pending: [PendingConflict] = []
        do {
            try planLevel(sources: sources, into: folder, move: move, insideMerge: false, state: &state, steps: &steps, pending: &pending)
        } catch let failure as Failure {
            return .failure(failure)
        } catch {
            return .failure(.cancelled)
        }
        var choices: [FileChoice] = []
        if !pending.isEmpty {
            guard let answers = resolveFiles(pending.map(\.conflict)), answers.count == pending.count else {
                return .failure(.cancelled)
            }
            choices = answers
        }
        var ops: [FileOp] = []
        for step in steps {
            switch step {
            case .op(let op):
                ops.append(op)
            case .conflict(let index):
                let item = pending[index]
                let transfer: (URL) -> FileOp = { item.move ? .move(item.conflict.source, $0) : .copy(item.conflict.source, $0) }
                switch choices[index] {
                case .skip:
                    break
                case .replace:
                    ops.append(.trash(item.conflict.destination))
                    ops.append(transfer(item.conflict.destination))
                case .keepBoth:
                    ops.append(transfer(item.keepBothURL))
                }
            }
        }
        return .success(ops)
    }

    /// `insideMerge`: folders inside a folder being merged merge too, without asking again (as in Explorer).
    private func planLevel(sources: [URL], into folder: URL, move: Bool, insideMerge: Bool, state: inout State, steps: inout [Step], pending: inout [PendingConflict]) throws {
        var plannedNames = Set<String>()
        func taken(_ name: String) -> Bool {
            plannedNames.contains(name.lowercased()) || exists(folder.appendingPathComponent(name))
        }

        for source in sources {
            let isFolder = isFolderLike(source)
            let name = targetName(for: source, topLevel: !insideMerge)

            if source.parentFolder.refersToSameFile(as: folder) {
                guard !move else { continue }  // Moving onto itself does nothing.
                let copyName = NameGenerator.copyName(for: source.lastPathComponent, isFolder: isFolder, exists: taken)
                plannedNames.insert(copyName.lowercased())
                steps.append(.op(.copy(source, folder.appendingPathComponent(copyName))))
                continue
            }

            let destination = folder.appendingPathComponent(name)
            let transfer: (URL) -> FileOp = { move ? .move(source, $0) : .copy(source, $0) }

            guard exists(destination) || plannedNames.contains(name.lowercased()) else {
                plannedNames.insert(name.lowercased())
                steps.append(.op(transfer(destination)))
                continue
            }

            // The "clashing" item is the source itself (e.g. reached through a differently cased path):
            // replacing it would trash the only copy, so there is nothing to do.
            if exists(destination), destination.refersToSameFile(as: source) { continue }

            /// The "report (2).txt" name, reserved so nothing else in this folder takes it.
            func keepBothURL() -> URL {
                let (base, ext) = NameGenerator.split(name, isFolder: isFolder)
                let unique = NameGenerator.uniqueName(base: base, ext: ext, exists: taken)
                plannedNames.insert(unique.lowercased())
                return folder.appendingPathComponent(unique)
            }

            if isMergeableFolder(source) && isMergeableFolder(destination) {
                let choice: FolderChoice
                if insideMerge {
                    choice = .merge
                } else if let remembered = state.folderChoice {
                    choice = remembered
                } else {
                    let answer = askAboutFolder(Conflict(name: name, destinationFolder: folder, remaining: max(state.folderConflictsLeft, 1)))
                    choice = answer.0
                    if answer.applyToAll { state.folderChoice = choice }
                }
                if !insideMerge { state.folderConflictsLeft -= 1 }
                switch choice {
                case .cancel:
                    throw Failure.cancelled
                case .skip:
                    continue
                case .keepBoth:
                    steps.append(.op(transfer(keepBothURL())))
                case .merge:
                    let children = (try? fileManager.contentsOfDirectory(at: source, includingPropertiesForKeys: [.isDirectoryKey, .isPackageKey], options: [])) ?? []
                    let sorted = children.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
                    try planLevel(sources: sorted, into: destination.normalizedFolder, move: move, insideMerge: true, state: &state, steps: &steps, pending: &pending)
                    // A move leaves the source folder behind; remove it once it's empty.
                    if move { steps.append(.op(.removeEmptyFolder(source))) }
                }
                continue
            }

            pending.append(PendingConflict(conflict: FileConflict(source: source, destination: destination), move: move, keepBothURL: keepBothURL()))
            steps.append(.conflict(pending.count - 1))
        }
    }

    private func exists(_ url: URL) -> Bool {
        fileManager.fileExists(atPath: url.path)
    }

    private func isFolderLike(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
    }

    /// Real folders merge; packages such as .app bundles behave like files.
    private func isMergeableFolder(_ url: URL) -> Bool {
        guard let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey, .isSymbolicLinkKey]) else { return false }
        return values.isDirectory == true && values.isPackage != true && values.isSymbolicLink != true
    }
}
