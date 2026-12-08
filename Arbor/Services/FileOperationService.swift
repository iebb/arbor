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

    /// Runs `ops` in the background, showing progress if it takes a while, then registers Undo.
    ///
    /// - `continueOnError`: keep going after a failed step (used where steps are independent, such as
    ///   deleting several items); otherwise the batch stops at the first failure.
    /// - `hooks.mapChanges`: rewrites what was done before Undo is registered (Extract Here records items
    ///   moved out of its staging folder as newly created, so Undo trashes them instead of moving them back).
    /// - `hooks.failures`: every step that failed, with its error, before `completion` runs.
    func run(
        _ ops: [FileOp],
        actionName: String,
        progressTitle: String,
        window: NSWindow?,
        presentErrors: Bool = true,
        continueOnError: Bool = false,
        hooks: RunHooks = RunHooks(),
        completion: (([FileChange], Error?) -> Void)? = nil
    ) {
        guard !ops.isEmpty else {
            completion?([], nil)
            return
        }
        let progress = OperationProgress(total: ops.count)
        let progressWindow = ProgressWindowController(title: progressTitle, progress: progress)
        progressWindow.scheduleShow(after: 0.6, over: window)

        Task.detached(priority: .userInitiated) {
            let engine = FileOpEngine(fileManager: FileManager())
            var changes: [FileChange] = []
            var failed: [(op: FileOp, error: Error)] = []
            for (index, op) in ops.enumerated() {
                if progress.isCancelled { break }
                progress.update(completed: index, currentName: op.itemName)
                do {
                    if let change = try engine.apply(op) { changes.append(change) }
                } catch {
                    failed.append((op, error))
                    if !continueOnError { break }
                }
            }
            progress.update(completed: ops.count, currentName: "")
            let finalChanges = changes
            let finalFailures = failed
            await MainActor.run {
                progressWindow.finish()
                let service = FileOperationService.shared
                service.didApply(hooks.mapChanges?(finalChanges) ?? finalChanges, actionName: actionName)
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

    private func didApply(_ changes: [FileChange], actionName: String) {
        guard !changes.isEmpty else { return }
        var touchedTrash = false
        for change in changes {
            switch change {
            case let .trashed(original, trashURL):
                touchedTrash = true
                if let trashURL { TrashService.shared.record(original: original, trashURL: trashURL) }
            case let .moved(from, _):
                if from.parentFolder.isTrashFolder { touchedTrash = true }
            default:
                break
            }
        }
        registerUndo(for: changes, actionName: actionName)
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
        undoManager.registerUndo(withTarget: self) { service in
            // Runs synchronously so NSUndoManager files the reverse action under Redo. Steps are
            // independent, so one item that can't be restored (renamed or locked since) doesn't
            // abandon the rest; Redo covers exactly what was undone.
            service.runNow(inverse, actionName: actionName, window: NSApp.keyWindow, continueOnError: true)
        }
        undoManager.setActionName(actionName)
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
        var planner = TransferPlanner(askAboutFile: askAboutFile, askAboutFolder: askAboutFolder)
        planner.destinationNames = destinationNames
        let ops: [FileOp]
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
        guard !ops.isEmpty else {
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
        let title = move
            ? String(localized: "Moving \(Format.items(sources.count)) to “\(Location.displayName(of: folder))”")
            : String(localized: "Copying \(Format.items(sources.count)) to “\(Location.displayName(of: folder))”")
        run(ops, actionName: actionName, progressTitle: title, window: window, hooks: RunHooks(mapChanges: mapChanges)) { changes, _ in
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

    private func askAboutFile(_ conflict: TransferPlanner.Conflict) -> (TransferPlanner.FileChoice, applyToAll: Bool) {
        let alert = NSAlert()
        alert.messageText = String(localized: "The destination already has a file named “\(conflict.name)”")
        alert.informativeText = String(localized: "in “\(Location.displayName(of: conflict.destinationFolder))”. Replacing moves the existing file to the Trash.")
        alert.addButton(withTitle: String(localized: "Replace"))
        alert.addButton(withTitle: String(localized: "Skip"))
        alert.addButton(withTitle: String(localized: "Keep Both"))
        alert.addButton(withTitle: String(localized: "Cancel"))
        addApplyToAll(alert, remaining: conflict.remaining)
        let response = alert.runModal()
        let applyToAll = alert.suppressionButton?.state == .on
        switch response {
        case .alertFirstButtonReturn: return (.replace, applyToAll)
        case .alertSecondButtonReturn: return (.skip, applyToAll)
        case .alertThirdButtonReturn: return (.keepBoth, applyToAll)
        default: return (.cancel, false)
        }
    }

    /// Explorer's "Confirm Folder Replace": merging keeps everything and only asks about files that clash.
    private func askAboutFolder(_ conflict: TransferPlanner.Conflict) -> (TransferPlanner.FolderChoice, applyToAll: Bool) {
        let alert = NSAlert()
        alert.messageText = String(localized: "This destination already contains a folder named “\(conflict.name)”")
        alert.informativeText = String(localized: "If any files have the same names, you'll be asked whether to replace those files.\n\nDo you want to merge the two folders?")
        alert.addButton(withTitle: String(localized: "Merge"))
        alert.addButton(withTitle: String(localized: "Skip"))
        alert.addButton(withTitle: String(localized: "Keep Both"))
        alert.addButton(withTitle: String(localized: "Cancel"))
        addApplyToAll(alert, remaining: conflict.remaining)
        let response = alert.runModal()
        let applyToAll = alert.suppressionButton?.state == .on
        switch response {
        case .alertFirstButtonReturn: return (.merge, applyToAll)
        case .alertSecondButtonReturn: return (.skip, applyToAll)
        case .alertThirdButtonReturn: return (.keepBoth, applyToAll)
        default: return (.cancel, false)
        }
    }

    private func addApplyToAll(_ alert: NSAlert, remaining: Int) {
        guard remaining > 1 else { return }
        alert.showsSuppressionButton = true
        alert.suppressionButton?.title = remaining - 1 == 1
            ? String(localized: "Do this for the next conflict")
            : String(localized: "Do this for the next \(remaining - 1) conflicts")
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
                ? "Are you sure you want to permanently delete “\(first.lastPathComponent)”?"
                : "Are you sure you want to permanently delete these \(urls.count) items?"
            alert.informativeText = String(localized: "You can't undo this action.")
            alert.alertStyle = .warning
            alert.addButton(withTitle: String(localized: "Delete"))
            alert.addButton(withTitle: String(localized: "Cancel"))
            guard alert.runModal() == .alertFirstButtonReturn else { return }
        }
        run(urls.map { .remove($0) }, actionName: "Delete", progressTitle: "Deleting \(Format.items(urls.count))", window: window) { _, _ in
            if urls.contains(where: { $0.parentFolder.isTrashFolder }) {
                TrashService.shared.forget(urls)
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
        let name = NameGenerator.uniqueName(base: "New folder", ext: nil) {
            FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path)
        }
        let url = folder.appendingPathComponent(name, isDirectory: true)
        return runNow([.createFolder(url)], actionName: "New Folder", window: window).isEmpty ? nil : url
    }

    func newTextDocument(in folder: URL, window: NSWindow?) -> URL? {
        let name = NameGenerator.uniqueName(base: "New Text Document", ext: "txt") {
            FileManager.default.fileExists(atPath: folder.appendingPathComponent($0).path)
        }
        let url = folder.appendingPathComponent(name)
        return runNow([.createFile(url)], actionName: "New Text Document", window: window).isEmpty ? nil : url
    }

    func newFile(from template: NewItemTemplate, in folder: URL, window: NSWindow?) -> URL? {
        do {
            let url = try NewItemTemplates.create(template, in: folder)
            didApply([.created(url)], actionName: template.title)
            return url
        } catch {
            present(error, window: window)
            return nil
        }
    }

    /// Creates a macOS Finder-compatible alias (shortcut) for `url` in `folder`.
    func createAlias(for url: URL, in folder: URL, window: NSWindow?) -> URL? {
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
        guard !urls.isEmpty else { return completion(nil) }
        let title = String(localized: "Compressing \(Format.items(urls.count))")
        let progressWindow = ProgressWindowController(title: title, progress: nil)
        progressWindow.scheduleShow(after: 0.6, over: window)
        Task.detached(priority: .userInitiated) {
            let result: Result<URL, Error>
            do {
                result = .success(try ArchiveService.compress(urls, format: format, into: destinationFolder))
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
                case .failure:
                    service.showAlert(
                        message: String(localized: "Arbor couldn't create the archive."),
                        info: nil,
                        window: window
                    )
                    completion(nil)
                }
            }
        }
    }

    /// Compresses `urls` using full 7-Zip–style `ArchiveCompressionOptions`.
    func compress(_ urls: [URL], options: ArchiveCompressionOptions, window: NSWindow?, completion: @escaping (URL?) -> Void) {
        guard !urls.isEmpty else { return completion(nil) }
        guard prepareArchiveDestination(options.destinationURL, sources: urls, window: window) else { return completion(nil) }
        let title = String(localized: "Compressing \(Format.items(urls.count))")
        let progressWindow = ProgressWindowController(title: title, progress: nil)
        progressWindow.scheduleShow(after: 0.6, over: window)
        Task.detached(priority: .userInitiated) {
            let result: Result<URL, Error>
            do {
                result = .success(try ArchiveService.compress(urls, options: options))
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
                case .failure:
                    service.showAlert(
                        message: String(localized: "Arbor couldn't create the archive."),
                        info: nil,
                        window: window
                    )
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
        let progressWindow = ProgressWindowController(title: title, progress: nil)
        progressWindow.scheduleShow(after: 0.6, over: window)
        Task.detached(priority: .userInitiated) {
            let result: Result<URL, Error>
            do {
                result = .success(createSubfolder
                    ? try ArchiveService.extractToNewFolder(archive, in: baseDir, password: password)
                    : try ArchiveService.extractToStaging(archive, in: baseDir, password: password))
            } catch {
                result = .failure(error)
            }
            await MainActor.run {
                progressWindow.finish()
                let service = FileOperationService.shared
                switch result {
                case .success(let extracted) where createSubfolder:
                    service.didApply([.created(extracted)], actionName: String(localized: "Extract"))
                    completion(extracted)
                case .success(let staging):
                    let items = (try? FileManager.default.contentsOfDirectory(at: staging, includingPropertiesForKeys: nil, options: [])) ?? []
                    service.transfer(items, to: baseDir, move: true, stagingFolder: staging, window: window) { _ in
                        completion(baseDir)
                    }
                case .failure:
                    let format = ArchiveFormat.detect(for: archive)
                    if password == nil, format == .zip || (format == .sevenZip && ArchiveService.sevenZipExecutablePath() != nil),
                       let entered = service.promptArchivePassword(for: archive.lastPathComponent) {
                        service.extract(archive, to: destinationFolder, createSubfolder: createSubfolder, password: entered, window: window, completion: completion)
                        return
                    }
                    service.showAlert(
                        message: String(localized: "Arbor couldn't extract “\(archive.lastPathComponent)”."),
                        info: String(localized: "The archive may be damaged, password-protected, or use an unsupported format."),
                        window: window
                    )
                    completion(nil)
                }
            }
        }
    }

    private func promptArchivePassword(for archiveName: String) -> String? {
        let alert = NSAlert()
        alert.messageText = String(localized: "Enter password for “\(archiveName)”")
        alert.informativeText = String(localized: "This archive may be password-protected.")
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
        let progressWindow = ProgressWindowController(title: title, progress: nil)
        progressWindow.scheduleShow(after: 0.6, over: window)
        Task.detached(priority: .userInitiated) {
            let result: Result<(staging: URL, item: URL), Error>
            do {
                result = .success(try ArchiveService.extractEntryToStaging(archive: archive, innerPath: innerPath, in: destinationFolder))
            } catch {
                result = .failure(error)
            }
            await MainActor.run {
                progressWindow.finish()
                let service = FileOperationService.shared
                switch result {
                case .success(let staged):
                    service.transfer([staged.item], to: destinationFolder, move: true, stagingFolder: staged.staging, window: window) { placed in
                        completion(placed.first)
                    }
                case .failure:
                    service.showAlert(
                        message: String(localized: "Arbor couldn't extract “\(entryName)”."),
                        info: nil,
                        window: window
                    )
                    completion(nil)
                }
            }
        }
    }

    // MARK: - Alerts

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
