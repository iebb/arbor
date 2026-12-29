import AppKit

/// Runs every file-system change Arbor makes, with one app-wide Undo/Redo stack
/// (Explorer's Ctrl+Z works across windows), conflict prompts and a progress window.
@MainActor
final class FileOperationService {
    static let shared = FileOperationService()

    let undoManager: UndoManager = {
        let manager = UndoManager()
        manager.levelsOfUndo = 100
        return manager
    }()

    private init() {}

    // MARK: - Running operations

    /// Runs `ops` in the background, showing Explorer's progress dialog if it takes a while, then
    /// registers Undo. The work is measured first ("Calculating…"), so the dialog can show items
    /// remaining, speed and time left; Pause and Cancel take effect mid-file.
    ///
    /// - `continueOnError`: keep going after a failed step (used where steps are independent, such as
    ///   deleting several items); otherwise the batch stops at the first failure.
    /// - `progressHighlights`: parts of `progressTitle` to show as links (the from/to folder names).
    /// - `registersUndo`: false when this run *is* an Undo or Redo (see `registerReversal`).
    /// - `hooks.mapChanges`: rewrites what was done before Undo is registered (Extract Here records items
    ///   moved out of its staging folder as newly created, so Undo trashes them instead of moving them back).
    /// - `hooks.failures`: every step that failed, with its error, before `completion` runs.
    func run(
        _ ops: [FileOp],
        actionName: String,
        progressTitle: String,
        progressHighlights: [String] = [],
        window: NSWindow?,
        presentErrors: Bool = true,
        continueOnError: Bool = false,
        registersUndo: Bool = true,
        hooks: RunHooks = RunHooks(),
        completion: (([FileChange], Error?) -> Void)? = nil
    ) {
        guard !ops.isEmpty, SandboxAccess.ensureAccess(for: ops) else {
            completion?([], nil)
            return
        }
        let progress = OperationProgress(total: ops.count)
        let progressWindow = ProgressWindowController(title: progressTitle, highlights: progressHighlights, progress: progress)
        progressWindow.scheduleShow(after: 0.6, over: window)

        Task.detached(priority: .userInitiated) {
            let sizes = OperationProgress.measure(ops) { progress.isCancelled }
            progress.setTotals(items: sizes.reduce(0) { $0 + $1.items }, bytes: sizes.reduce(0) { $0 + $1.bytes })
            let engine = FileOpEngine(fileManager: FileManager(), progress: progress)
            var changes: [FileChange] = []
            var failed: [(op: FileOp, error: Error)] = []
            var itemsBefore = 0
            var bytesBefore: Int64 = 0
            for (index, op) in ops.enumerated() {
                if !progress.waitWhilePaused() { break }
                progress.setCurrentName(op.itemName)
                do {
                    if let change = try engine.apply(op) { changes.append(change) }
                } catch let error as CocoaError where error.code == .userCancelled {
                    break
                } catch {
                    failed.append((op, error))
                    if !continueOnError { break }
                }
                itemsBefore += sizes[index].items
                bytesBefore += sizes[index].bytes
                progress.settle(itemsDone: itemsBefore, bytesDone: bytesBefore)
            }
            let finalChanges = changes
            let finalFailures = failed
            await MainActor.run {
                progressWindow.finish()
                let service = FileOperationService.shared
                service.didApply(hooks.mapChanges?(finalChanges) ?? finalChanges, actionName: actionName, registersUndo: registersUndo)
                hooks.failures?(finalFailures)
                let firstError = finalFailures.first?.error
                if let firstError, presentErrors { service.present(firstError, window: window) }
                completion?(finalChanges, firstError)
            }
        }
    }

    /// Optional extras for `run` (a struct, so a trailing closure always means `completion`).
    struct RunHooks {
        var mapChanges: (([FileChange]) -> [FileChange])?
        var failures: (([(op: FileOp, error: Error)]) -> Void)?
    }

    /// Runs quick operations (rename, new folder, undo/redo) right away on the main thread.
    /// With `continueOnError`, a failed step doesn't stop the rest; all failures are reported together.
    @discardableResult
    func runNow(_ ops: [FileOp], actionName: String, window: NSWindow?, continueOnError: Bool = false) -> [FileChange] {
        guard SandboxAccess.ensureAccess(for: ops) else { return [] }
        let engine = FileOpEngine(fileManager: FileManager.default)
        var changes: [FileChange] = []
        var failed: [(op: FileOp, error: Error)] = []
        for op in ops {
            do {
                if let change = try engine.apply(op) { changes.append(change) }
            } catch {
                failed.append((op, error))
                if !continueOnError { break }
            }
        }
        didApply(changes, actionName: actionName)
        if failed.count == 1 {
            present(failed[0].error, window: window)
        } else if failed.count > 1 {
            let names = failed.prefix(5).map { "“\($0.op.itemName)”" }.joined(separator: ", ")
            showAlert(
                message: String(localized: "\(failed.count) items couldn't be changed."),
                info: names + (failed.count > 5 ? ", …" : "") + "\n\n" + failed[0].error.localizedDescription,
                window: window
            )
        }
        return changes
    }

    private func didApply(_ changes: [FileChange], actionName: String, registersUndo: Bool = true) {
        guard !changes.isEmpty else { return }
        var touchedTrash = false
        var trashed: [(original: URL, trashURL: URL)] = []
        for change in changes {
            switch change {
            case let .trashed(original, trashURL):
                touchedTrash = true
                if let trashURL { trashed.append((original, trashURL)) }
            case let .moved(from, _):
                if from.parentFolder.isTrashFolder { touchedTrash = true }
            case let .rotated(url, _):
                IconCache.forget(url)
            default:
                break
            }
        }
        TrashService.shared.record(trashed)
        if registersUndo { registerUndo(for: changes, actionName: actionName) }
        var folderKeys = Set(changes.flatMap(\.affectedFolders).map(\.pathKey))
        if touchedTrash {
            folderKeys.insert(FileManager.default.userTrashURL.pathKey)
            NotificationCenter.default.post(name: .arborTrashChanged, object: self)
        }
        let folders = Array(folderKeys).map { URL(fileURLWithPath: $0, isDirectory: true) }
        NotificationCenter.default.post(name: .arborFoldersChanged, object: self, userInfo: ["folders": folders])
    }

    private func registerUndo(for changes: [FileChange], actionName: String) {
        let inverse = changes.reversed().compactMap(\.inverse)
        guard !inverse.isEmpty else { return }
        registerReversal(Reversal(ops: inverse), actionName: actionName)
    }

    /// The operations that reverse a step on the Undo or Redo stack. They're known only once that step
    /// has finished running in the background, so the object is registered first and filled in later.
    private final class Reversal {
        var ops: [FileOp]
        var isReady: Bool
        /// A Redo (or Undo) requested before this was ready runs as soon as it is.
        var whenReady: (() -> Void)?

        init(ops: [FileOp] = [], isReady: Bool = true) {
            self.ops = ops
            self.isReady = isReady
        }

        func fill(_ ops: [FileOp]) {
            self.ops = ops
            isReady = true
            let next = whenReady
            whenReady = nil
            next?()
        }
    }

    /// Undo and Redo run in the background with a progress dialog, like any other operation, so undoing
    /// a large move between drives never freezes the app. NSUndoManager needs the opposite action
    /// registered while it is still undoing (or redoing), so that's done straight away with an empty
    /// `Reversal`, filled in when the background work finishes. Steps are independent: one item that
    /// can't be restored doesn't stop the rest, and Redo covers exactly what was undone.
    private func registerReversal(_ reversal: Reversal, actionName: String) {
        undoManager.registerUndo(withTarget: self) { service in
            let undoing = service.undoManager.isUndoing
            let opposite = Reversal(isReady: false)
            service.registerReversal(opposite, actionName: actionName)
            let perform = {
                let ops = reversal.ops
                guard !ops.isEmpty else { return opposite.fill([]) }
                let header = service.reversalHeader(for: ops, actionName: actionName, undoing: undoing)
                service.run(ops, actionName: actionName, progressTitle: header.title, progressHighlights: header.highlights,
                            window: NSApp.keyWindow, continueOnError: true, registersUndo: false) { changes, _ in
                    opposite.fill(changes.reversed().compactMap(\.inverse))
                }
            }
            if reversal.isReady { perform() } else { reversal.whenReady = perform }
        }
        undoManager.setActionName(actionName)
    }

    /// The progress title for an Undo or Redo: Explorer's wording when it's a move or a delete.
    private func reversalHeader(for ops: [FileOp], actionName: String, undoing: Bool) -> (title: String, highlights: [String]) {
        let moves = ops.compactMap { op -> (URL, URL)? in
            if case let .move(from, to) = op { return (from, to) }
            return nil
        }
        if moves.count == ops.count, let first = moves.first {
            return Self.transferHeader(sources: moves.map(\.0), to: first.1.parentFolder, move: true)
        }
        if ops.allSatisfy({ if case .trash = $0 { return true }; return false }) {
            return (String(localized: "Moving \(Format.items(ops.count)) to the Trash"), [])
        }
        return (undoing ? String(localized: "Undoing \(actionName)") : String(localized: "Redoing \(actionName)"), [])
    }

    /// "Moving 3 items from Downloads to Documents", with the folder names as links (Explorer's header).
    static func transferHeader(sources: [URL], to folder: URL, move: Bool) -> (title: String, highlights: [String]) {
        let count = Format.items(sources.count)
        let destination = Location.displayName(of: folder)
        let parents = Set(sources.map { $0.parentFolder.pathKey })
        if parents.count == 1, let parent = sources.first?.parentFolder, !parent.isSameItem(as: folder) {
            let origin = Location.displayName(of: parent)
            let title = move
                ? String(localized: "Moving \(count) from \(origin) to \(destination)")
                : String(localized: "Copying \(count) from \(origin) to \(destination)")
            return (title, [origin, destination])
        }
        let title = move
            ? String(localized: "Moving \(count) to “\(destination)”")
            : String(localized: "Copying \(count) to “\(destination)”")
        return (title, [destination])
    }

    // MARK: - Copy / move

    /// Pastes or drops `sources` into `folder`. Calls back with the top-level items that resulted
    /// (a merged folder counts as the folder it was merged into).
    ///
    /// - `destinationNames`: names for the top-level items at the destination, keyed by source `pathKey`.
    /// - `stagingFolder`: the sources are freshly extracted files in this Arbor-owned folder. Moving them
    ///   out is recorded as creating them (Undo trashes them), and the folder is removed afterwards.
    func transfer(
        _ sources: [URL],
        to folder: URL,
        move: Bool,
        destinationNames: [String: String] = [:],
        stagingFolder: URL? = nil,
        window: NSWindow?,
        completion: (([URL]) -> Void)? = nil
    ) {
        let removeStaging = {
            if let stagingFolder { try? FileManager.default.removeItem(at: stagingFolder) }
        }
        // Before planning: conflicts can't be found in a folder Arbor may not read.
        guard SandboxAccess.ensureAccess(toChange: folder) else {
            removeStaging()
            completion?([])
            return
        }
        let header = Self.transferHeader(sources: sources, to: folder, move: move)
        var planner = TransferPlanner(
            resolveFiles: { conflicts in
                ReplaceOrSkipDialog.resolve(conflicts, header: header.title, highlights: header.highlights, sourceFolder: sources.first?.parentFolder, destinationFolder: folder)
            },
            askAboutFolder: { conflict in
                ConfirmFolderReplaceDialog.ask(conflict, source: sources.first { $0.lastPathComponent == conflict.name } ?? folder, move: move)
            }
        )
        planner.destinationNames = destinationNames
        var ops: [FileOp]
        switch planner.plan(sources: sources, into: folder, move: move) {
        case .success(let planned):
            ops = planned
        case .failure(.intoItself(let name)):
            removeStaging()
            showAlert(
                message: String(localized: "The destination folder is a subfolder of the source folder."),
                info: move ? String(localized: "“\(name)” can't be moved into itself.") : String(localized: "“\(name)” can't be copied into itself."),
                window: window
            )
            completion?([])
            return
        case .failure(.cancelled):
            removeStaging()
            completion?([])
            return
        }
        guard !ops.isEmpty, confirmPermanentReplace(&ops) else {
            removeStaging()
            completion?([])
            return
        }
        let mapChanges: (([FileChange]) -> [FileChange])? = stagingFolder.map { staging in
            // Compare raw paths: `staging` is canonical (see ArchiveService.makeStagingFolder) and everything
            // moved out of it was listed from it, so it shares its prefix. `pathKey` can't be used:
            // standardizing drops a leading /private only while a path exists, and the moved items no
            // longer do while the staging folder still does.
            let prefix = staging.path.hasSuffix("/") ? staging.path : staging.path + "/"
            let insideStaging: (URL) -> Bool = { $0.path.hasPrefix(prefix) || $0.path == staging.path }
            return { changes in
                return changes.compactMap { change in
                    switch change {
                    case let .moved(from, to) where insideStaging(from): return .created(to)
                    case let .removedEmptyFolder(url) where insideStaging(url): return nil
                    default: return change
                    }
                }
            }
        }
        let actionName = stagingFolder != nil ? String(localized: "Extract") : (move ? String(localized: "Move") : String(localized: "Copy"))
        let names = sources.map { destinationNames[$0.pathKey] ?? $0.lastPathComponent }
        let mergedInto: [URL] = names.map { folder.appendingPathComponent($0) }.filter { target in
            ops.contains { op in
                switch op {
                case .copy(_, let to), .move(_, let to): return to.isDescendant(of: target)
                default: return false
                }
            }
        }
        run(ops, actionName: actionName, progressTitle: header.title, progressHighlights: header.highlights, window: window, hooks: RunHooks(mapChanges: mapChanges)) { changes, _ in
            removeStaging()
            let placed: [URL] = changes.compactMap { change in
                switch change {
                case .copied(_, let to), .moved(_, let to): return to.parentFolder.isSameItem(as: folder) ? to : nil
                default: return nil
                }
            }
            completion?(placed + mergedInto)
        }
    }

    /// Replacing moves the old file to the Trash. On a drive without one (network shares), Explorer's
    /// rule applies: say the old files will be deleted permanently and ask once. Returns false to cancel.
    private func confirmPermanentReplace(_ ops: inout [FileOp]) -> Bool {
        let permanent = ops.indices.filter { index in
            guard case .trash(let url) = ops[index] else { return false }
            return !FileOpEngine.volumeHasTrash(url)
        }
        guard !permanent.isEmpty else { return true }
        let names = permanent.compactMap { index -> String? in
            if case .trash(let url) = ops[index] { return url.lastPathComponent }
            return nil
        }
        guard ExplorerDialog.confirmPermanentReplace(names: names) else { return false }
        for index in permanent {
            if case .trash(let url) = ops[index] { ops[index] = .remove(url) }
        }
        return true
    }

    // MARK: - Delete

    func trash(_ urls: [URL], window: NSWindow?) {
        guard !urls.isEmpty else { return }
        let title = String(localized: "Moving \(Format.items(urls.count)) to the Trash")
        // Each item is independent: one that can't be trashed doesn't stop the others.
        run(urls.map { .trash($0) }, actionName: String(localized: "Delete"), progressTitle: title, window: window,
            presentErrors: false, continueOnError: true, hooks: RunHooks(failures: { [weak self] failed in
            guard let self, !failed.isEmpty else { return }
            func isNoTrash(_ error: Error) -> Bool {
                let nsError = error as NSError
                return nsError.domain == NSCocoaErrorDomain && nsError.code == CocoaError.featureUnsupported.rawValue
            }
            // Offer permanent deletion only for items whose drive really has no Trash. Anything that
            // failed for another reason (locked, permissions…) is reported and left alone.
            let noTrash: [URL] = failed.compactMap { entry in
                guard isNoTrash(entry.error), case .trash(let url) = entry.op else { return nil }
                return url
            }
            if let other = failed.first(where: { !isNoTrash($0.error) }) {
                self.present(other.error, window: window)
            }
            guard let first = noTrash.first else { return }
            let alert = NSAlert()
            alert.messageText = noTrash.count == 1
                ? String(localized: "“\(first.lastPathComponent)” can't be moved to the Trash.")
                : String(localized: "These \(noTrash.count) items can't be moved to the Trash.")
            alert.informativeText = noTrash.count == 1
                ? String(localized: "This drive doesn't have a Trash. Do you want to delete it permanently?")
                : String(localized: "This drive doesn't have a Trash. Do you want to delete them permanently?")
            alert.alertStyle = .warning
            alert.addButton(withTitle: String(localized: "Delete"))
            alert.addButton(withTitle: String(localized: "Cancel"))
            if alert.runModal() == .alertFirstButtonReturn {
                self.deletePermanently(noTrash, window: window, confirm: false)
            }
        }))
    }

    /// Shift+Delete: no Trash, no Undo, so Explorer asks first.
    func deletePermanently(_ urls: [URL], window: NSWindow?, confirm: Bool = true) {
        guard let first = urls.first else { return }
        if confirm {
            let alert = NSAlert()
            alert.messageText = urls.count == 1
                ? String(localized: "Are you sure you want to permanently delete “\(first.lastPathComponent)”?")
                : String(localized: "Are you sure you want to permanently delete these \(urls.count) items?")
            alert.informativeText = String(localized: "You can't undo this action.")
            alert.alertStyle = .warning
            alert.addButton(withTitle: String(localized: "Delete"))
            alert.addButton(withTitle: String(localized: "Cancel"))
            guard alert.runModal() == .alertFirstButtonReturn else { return }
        }
        run(urls.map { .remove($0) }, actionName: String(localized: "Delete"), progressTitle: String(localized: "Deleting \(Format.items(urls.count))"), window: window, continueOnError: true) { _, _ in
            if urls.contains(where: { $0.parentFolder.isTrashFolder }) {
                TrashService.shared.forget(urls.filter { !FileManager.default.fileExists(atPath: $0.path) })
                NotificationCenter.default.post(name: .arborTrashChanged, object: self)
            }
            let folders = Array(Set(urls.map { $0.parentFolder.pathKey })).map { URL(fileURLWithPath: $0, isDirectory: true) }
            NotificationCenter.default.post(name: .arborFoldersChanged, object: self, userInfo: ["folders": folders])
        }
    }

    // MARK: - Rename and create

    /// Renames one item. Returns the new URL, or nil if nothing changed.
    @discardableResult
    func rename(_ url: URL, to newName: String, window: NSWindow?) -> URL? {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed != url.lastPathComponent else { return nil }
        if let problem = NameGenerator.validate(trimmed) {
            showAlert(message: problem, info: nil, window: window)
            return nil
        }
        let destination = url.deletingLastPathComponent().appendingPathComponent(trimmed)
        let destinationExists = FileManager.default.fileExists(atPath: destination.path)
        // On a case-insensitive volume, "foo" → "Foo" finds the item itself under the new name; only
        // then is the detour through a temporary name needed. On a case-sensitive volume an existing
        // "Foo" is a different file and must not be touched.
        let caseOnlyChange = destinationExists && destination.refersToSameFile(as: url)
        if destinationExists && !caseOnlyChange {
            showAlert(message: String(localized: "There is already a file with the same name in this location."), info: String(localized: "“\(trimmed)”"), window: window)
            return nil
        }
        let ops: [FileOp]
        if caseOnlyChange {
            let temp = url.deletingLastPathComponent().appendingPathComponent(".arbor-rename-\(UUID().uuidString)")
            ops = [.move(url, temp), .move(temp, destination)]
        } else {
            ops = [.move(url, destination)]
        }
        return applyAllOrNothing(ops, actionName: String(localized: "Rename"), window: window) ? destination : nil
    }

    /// Explorer's multi-rename: "Holiday (1).jpg", "Holiday (2).jpg" … Returns (old, new) pairs.
    func batchRename(_ urls: [URL], base: String, window: NSWindow?) -> [(from: URL, to: URL)] {
        if let problem = NameGenerator.validate(base) {
            showAlert(message: problem, info: nil, window: window)
            return []
        }
        let originals = urls.map { url -> (name: String, isFolder: Bool) in
            let isFolder = (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
            return (url.lastPathComponent, isFolder)
        }
        let names = NameGenerator.batchNames(base: base.trimmingCharacters(in: .whitespaces), originals: originals)
        let pairs = Self.plannableRenames(zip(urls, names).map { url, name in
            (from: url, to: url.deletingLastPathComponent().appendingPathComponent(name))
        })
        guard !pairs.isEmpty else { return [] }
        // Two passes through temporary names so items can swap names safely.
        var firstPass: [FileOp] = []
        var secondPass: [FileOp] = []
        for pair in pairs {
            let temp = pair.from.deletingLastPathComponent().appendingPathComponent(".arbor-rename-\(UUID().uuidString)")
            firstPass.append(.move(pair.from, temp))
            secondPass.append(.move(temp, pair.to))
        }
        return applyAllOrNothing(firstPass + secondPass, actionName: String(localized: "Rename"), window: window) ? pairs : []
    }

    /// The renames that can actually happen. A new name must be free, or held by an item that is itself
    /// being renamed in this batch. Dropping one rename can make another's new name stay taken, so this
    /// repeats until nothing changes; otherwise an item could be left under its temporary name.
    nonisolated static func plannableRenames(_ candidates: [(from: URL, to: URL)]) -> [(from: URL, to: URL)] {
        var pairs = candidates.filter { $0.from.lastPathComponent != $0.to.lastPathComponent }
        while true {
            let current = pairs
            pairs = current.filter { pair in
                !FileManager.default.fileExists(atPath: pair.to.path)
                    || current.contains { pair.to.refersToSameFile(as: $0.from) }
            }
            if pairs.count == current.count { return pairs }
        }
    }

    /// Applies `ops` in order. If any step fails, the ones already done are reversed so nothing is left
    /// half-renamed (for example hidden under a temporary name), and the error is shown.
    private func applyAllOrNothing(_ ops: [FileOp], actionName: String, window: NSWindow?) -> Bool {
        guard SandboxAccess.ensureAccess(for: ops) else { return false }
        let engine = FileOpEngine(fileManager: FileManager.default)
        var done: [FileChange] = []
        do {
            for op in ops {
                if let change = try engine.apply(op) { done.append(change) }
            }
        } catch {
            for inverse in done.reversed().compactMap(\.inverse) {
                _ = try? engine.apply(inverse)
            }
            let folders = Array(Set(done.flatMap(\.affectedFolders).map(\.pathKey))).map { URL(fileURLWithPath: $0, isDirectory: true) }
            NotificationCenter.default.post(name: .arborFoldersChanged, object: self, userInfo: ["folders": folders])
            present(error, window: window)
            return false
        }
        didApply(done, actionName: actionName)
        return true
    }

    func newFolder(in folder: URL, window: NSWindow?) -> URL? {
        let name = NameGenerator.uniqueName(base: String(localized: "New folder", comment: "Name of a newly created folder"), ext: nil) {
            FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path)
        }
        let url = folder.appendingPathComponent(name, isDirectory: true)
        return runNow([.createFolder(url)], actionName: String(localized: "New Folder"), window: window).isEmpty ? nil : url
    }

    func newTextDocument(in folder: URL, window: NSWindow?) -> URL? {
        let name = NameGenerator.uniqueName(base: String(localized: "New Text Document"), ext: "txt") {
            FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path)
        }
        let url = folder.appendingPathComponent(name)
        return runNow([.createFile(url)], actionName: String(localized: "New Text Document"), window: window).isEmpty ? nil : url
    }

    func newFile(from template: NewItemTemplate, in folder: URL, window: NSWindow?) -> URL? {
        guard SandboxAccess.ensureAccess(toChange: folder) else { return nil }
        do {
            let url = try NewItemTemplates.create(template, in: folder)
            didApply([.created(url)], actionName: template.title)
            return url
        } catch {
            present(error, window: window)
            return nil
        }
    }

    /// Creates macOS Finder-compatible aliases (shortcuts) for `urls` in `folder`. Returns the new aliases.
    @discardableResult
    func createAliases(for urls: [URL], in folder: URL, window: NSWindow?) -> [URL] {
        guard SandboxAccess.ensureAccess(toChange: folder) else { return [] }
        return urls.compactMap { createAlias(for: $0, in: folder, window: window) }
    }

    private func createAlias(for url: URL, in folder: URL, window: NSWindow?) -> URL? {
        let base = url.lastPathComponent + " " + String(localized: "alias")
        let name = NameGenerator.uniqueName(base: base, ext: nil) {
            FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path)
        }
        let destination = folder.appendingPathComponent(name)
        do {
            let bookmark = try url.bookmarkData(options: .suitableForBookmarkFile, includingResourceValuesForKeys: nil, relativeTo: nil)
            try URL.writeBookmarkData(bookmark, to: destination)
            didApply([.created(destination)], actionName: String(localized: "Create Alias"))
            return destination
        } catch {
            present(error, window: window)
            return nil
        }
    }

    // MARK: - Archives (ZIP / TAR)

    /// Compresses `urls` into an archive of the chosen format. Calls back with the new archive URL.
    func compress(_ urls: [URL], format: ArchiveFormat = .zip, into destinationFolder: URL? = nil, window: NSWindow?, completion: @escaping (URL?) -> Void) {
        guard let first = urls.first, SandboxAccess.ensureAccess(toChange: destinationFolder ?? first.parentFolder) else { return completion(nil) }
        let title = String(localized: "Compressing \(Format.items(urls.count))")
        let cancellation = ArchiveCancellation()
        let progressWindow = ProgressWindowController(title: title, progress: nil, onCancel: cancellation.cancel)
        progressWindow.scheduleShow(after: 0.6, over: window)
        Task.detached(priority: .userInitiated) {
            let result: Result<URL, Error>
            do {
                result = .success(try ArchiveCancellation.$current.withValue(cancellation) {
                    try ArchiveService.compress(urls, format: format, into: destinationFolder)
                })
            } catch {
                result = .failure(error)
            }
            await MainActor.run {
                progressWindow.finish()
                let service = FileOperationService.shared
                switch result {
                case .success(let destination):
                    service.didApply([.created(destination)], actionName: String(localized: "Compress"))
                    completion(destination)
                case .failure(let error):
                    service.showArchiveFailure(error, message: String(localized: "Arbor couldn't create the archive."), window: window)
                    completion(nil)
                }
            }
        }
    }

    /// Compresses `urls` using full 7-Zip–style `ArchiveCompressionOptions`.
    func compress(_ urls: [URL], options: ArchiveCompressionOptions, window: NSWindow?, completion: @escaping (URL?) -> Void) {
        guard !urls.isEmpty, SandboxAccess.ensureAccess(toChange: options.destinationURL.parentFolder) else { return completion(nil) }
        guard prepareArchiveDestination(options.destinationURL, sources: urls, window: window) else { return completion(nil) }
        let title = String(localized: "Compressing \(Format.items(urls.count))")
        let cancellation = ArchiveCancellation()
        let progressWindow = ProgressWindowController(title: title, progress: nil, onCancel: cancellation.cancel)
        progressWindow.scheduleShow(after: 0.6, over: window)
        Task.detached(priority: .userInitiated) {
            let result: Result<URL, Error>
            do {
                result = .success(try ArchiveCancellation.$current.withValue(cancellation) {
                    try ArchiveService.compress(urls, options: options)
                })
            } catch {
                result = .failure(error)
            }
            await MainActor.run {
                progressWindow.finish()
                let service = FileOperationService.shared
                switch result {
                case .success(let destination):
                    service.didApply([.created(destination)], actionName: String(localized: "Compress"))
                    if options.deleteAfterCompression {
                        service.trash(urls, window: window)
                    }
                    completion(destination)
                case .failure(let error):
                    service.showArchiveFailure(error, message: String(localized: "Arbor couldn't create the archive."), window: window)
                    completion(nil)
                }
            }
        }
    }

    /// Makes sure an archive can be written at `destination`. If something already has that name, asks
    /// whether to replace it and moves it to the Trash (so Undo brings it back). Returns false if the
    /// user cancelled or the name is one of the items being compressed.
    private func prepareArchiveDestination(_ destination: URL, sources: [URL], window: NSWindow?) -> Bool {
        do {
            try ArchiveService.checkDestination(destination, sources: sources)
            return true
        } catch ArchiveError.destinationExists {
            let alert = NSAlert()
            alert.messageText = String(localized: "“\(destination.lastPathComponent)” already exists. Do you want to replace it?")
            alert.informativeText = String(localized: "The existing item will be moved to the Trash.")
            alert.alertStyle = .warning
            alert.addButton(withTitle: String(localized: "Replace"))
            alert.addButton(withTitle: String(localized: "Cancel"))
            guard alert.runModal() == .alertFirstButtonReturn else { return false }
            return !runNow([.trash(destination)], actionName: String(localized: "Replace"), window: window).isEmpty
        } catch {
            showAlert(message: error.localizedDescription, info: nil, window: window)
            return false
        }
    }

    /// Extracts `archive` (ZIP, 7z, TAR, TAR.GZ, TAR.BZ2, TAR.XZ) into `destinationFolder`.
    /// Prompts for a password automatically if extraction fails on an encrypted archive.
    ///
    /// With `createSubfolder`, everything goes into a new folder named after the archive. Without it
    /// (Extract Here), the archive is unpacked into a staging folder first and the items are then moved
    /// into place like a paste: clashes ask Replace / Skip / Keep both, and Undo removes them again.
    func extract(_ archive: URL, to destinationFolder: URL? = nil, createSubfolder: Bool = true, password: String? = nil, window: NSWindow?, completion: @escaping (URL?) -> Void) {
        let title = String(localized: "Extracting “\(archive.lastPathComponent)”")
        let baseDir = destinationFolder ?? archive.parentFolder
        guard SandboxAccess.ensureAccess(toChange: baseDir) else { return completion(nil) }
        let cancellation = ArchiveCancellation()
        let progressWindow = ProgressWindowController(title: title, progress: nil, onCancel: cancellation.cancel)
        progressWindow.scheduleShow(after: 0.6, over: window)
        // A password typed earlier for this archive (opening one of its entries) is tried first.
        let effectivePassword = password ?? ArchivePasswords.password(for: archive)
        Task.detached(priority: .userInitiated) {
            let result: Result<URL, Error>
            do {
                result = .success(try ArchiveCancellation.$current.withValue(cancellation) {
                    createSubfolder
                        ? try ArchiveService.extractToNewFolder(archive, in: baseDir, password: effectivePassword)
                        : try ArchiveService.extractToStaging(archive, in: baseDir, password: effectivePassword)
                })
            } catch {
                result = .failure(error)
            }
            await MainActor.run {
                progressWindow.finish()
                let service = FileOperationService.shared
                if case .success = result, let effectivePassword, !effectivePassword.isEmpty {
                    ArchivePasswords.remember(effectivePassword, for: archive)
                }
                switch result {
                case .success(let extracted) where createSubfolder:
                    service.didApply([.created(extracted)], actionName: String(localized: "Extract"))
                    completion(extracted)
                case .success(let staging):
                    let items = (try? FileManager.default.contentsOfDirectory(at: staging, includingPropertiesForKeys: nil, options: [])) ?? []
                    service.transfer(items, to: baseDir, move: true, stagingFolder: staging, window: window) { _ in
                        completion(baseDir)
                    }
                case .failure(let error):
                    if Self.isCancellation(error) { return completion(nil) }
                    let format = ArchiveFormat.detect(for: archive)
                    if password == nil, format == .zip || (format == .sevenZip && ArchiveService.sevenZipExecutablePath() != nil),
                       let entered = service.promptArchivePassword(for: archive.lastPathComponent) {
                        service.extract(archive, to: destinationFolder, createSubfolder: createSubfolder, password: entered, window: window, completion: completion)
                        return
                    }
                    let reason = (error as? ArchiveError)?.errorDescription
                    service.showAlert(
                        message: String(localized: "Arbor couldn't extract “\(archive.lastPathComponent)”."),
                        info: [reason, String(localized: "The archive may be damaged, password-protected, or use an unsupported format.")]
                            .compactMap { $0 }.joined(separator: "\n\n"),
                        window: window
                    )
                    completion(nil)
                }
            }
        }
    }

    /// Runs `work` (extracting entries of `archive`) in the background. When it fails because the entry is
    /// encrypted, asks for the password (again after a wrong one), remembers it for the archive and tries
    /// once more, so the next entry opens without asking. `completion` runs on the main thread.
    func withArchivePassword<T>(archive: URL, work: @escaping () throws -> T, completion: @escaping (Result<T, Error>) -> Void) {
        Task.detached(priority: .userInitiated) {
            let result = Result { try work() }
            await MainActor.run {
                if case .failure(ArchiveError.passwordRequired(let wrong)) = result {
                    if wrong { ArchivePasswords.forget(archive) }
                    guard let entered = self.promptArchivePassword(for: archive.lastPathComponent, wrong: wrong) else {
                        return completion(.failure(CocoaError(.userCancelled)))
                    }
                    ArchivePasswords.remember(entered, for: archive)
                    self.withArchivePassword(archive: archive, work: work, completion: completion)
                    return
                }
                completion(result)
            }
        }
    }

    /// The same, for code already on a background queue (a drag's file promise): asks on the main thread
    /// and waits for the answer.
    nonisolated static func extractingWithPassword<T>(archive: URL, work: () throws -> T) throws -> T {
        while true {
            do {
                return try work()
            } catch ArchiveError.passwordRequired(let wrong) {
                if wrong { ArchivePasswords.forget(archive) }
                let ask = { MainActor.assumeIsolated { FileOperationService.shared.promptArchivePassword(for: archive.lastPathComponent, wrong: wrong) } }
                let entered = Thread.isMainThread ? ask() : DispatchQueue.main.sync(execute: ask)
                guard let entered else { throw CocoaError(.userCancelled) }
                ArchivePasswords.remember(entered, for: archive)
            }
        }
    }

    func promptArchivePassword(for archiveName: String, wrong: Bool = false) -> String? {
        let alert = NSAlert()
        alert.messageText = String(localized: "Enter password for “\(archiveName)”")
        alert.informativeText = wrong
            ? String(localized: "The password is incorrect. Try again.")
            : String(localized: "This archive may be password-protected.")
        alert.addButton(withTitle: String(localized: "OK"))
        alert.addButton(withTitle: String(localized: "Cancel"))
        let field = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        let value = field.stringValue
        return value.isEmpty ? nil : value
    }

    /// Extracts a single entry from an archive into `destinationFolder`, with the usual conflict prompts
    /// and Undo (it's unpacked into a staging folder first, then moved into place).
    func extractArchiveEntry(archive: URL, innerPath: String, to destinationFolder: URL, window: NSWindow?, completion: @escaping (URL?) -> Void) {
        let entryName = (innerPath as NSString).lastPathComponent
        let title = String(localized: "Extracting “\(entryName)”")
        let cancellation = ArchiveCancellation()
        let progressWindow = ProgressWindowController(title: title, progress: nil, onCancel: cancellation.cancel)
        progressWindow.scheduleShow(after: 0.6, over: window)
        withArchivePassword(archive: archive, work: {
            try ArchiveCancellation.$current.withValue(cancellation) {
                try ArchiveService.extractEntryToStaging(archive: archive, innerPath: innerPath, in: destinationFolder)
            }
        }) { result in
            progressWindow.finish()
            let service = FileOperationService.shared
            switch result {
            case .success(let staged):
                service.transfer([staged.item], to: destinationFolder, move: true, stagingFolder: staged.staging, window: window) { placed in
                    completion(placed.first)
                }
            case .failure(let error):
                service.showArchiveFailure(error, message: String(localized: "Arbor couldn't extract “\(entryName)”."), window: window)
                completion(nil)
            }
        }
    }

    // MARK: - Alerts

    private static func isCancellation(_ error: Error) -> Bool {
        (error as? CocoaError)?.code == .userCancelled
    }

    /// An archive tool failed: says what it reported. Nothing is shown when the user cancelled.
    private func showArchiveFailure(_ error: Error, message: String, window: NSWindow?) {
        guard !Self.isCancellation(error) else { return }
        let reason = (error as? ArchiveError)?.errorDescription ?? (error as NSError).localizedDescription
        showAlert(message: message, info: reason, window: window)
    }

    func present(_ error: Error, window: NSWindow?) {
        let alert = NSAlert(error: error)
        if let window, window.attachedSheet == nil {
            alert.beginSheetModal(for: window)
        } else {
            alert.runModal()
        }
    }

    func showAlert(message: String, info: String?, window: NSWindow?) {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = info ?? ""
        if let window, window.attachedSheet == nil {
            alert.beginSheetModal(for: window)
        } else {
            alert.runModal()
        }
    }
}
