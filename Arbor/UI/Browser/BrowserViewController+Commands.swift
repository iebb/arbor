import AppKit
import Quartz

/// Every command a user can run, whether from the menu bar, command bar, a context menu or a shortcut.
/// Context-menu items carry their target URLs in `representedObject` as `[URL]`.
extension BrowserViewController: NSMenuItemValidation {
    // MARK: Targets

    /// The items a command acts on: the context-menu target, the tree's folder when the tree has focus,
    /// or the selection in the folder view.
    func targetURLs(_ sender: Any?) -> [URL] {
        if let item = sender as? NSMenuItem, let urls = item.representedObject as? [URL] { return urls }
        if navigationPane.hasFocus {
            guard let node = navigationPane.selectedNode, node.kind != .thisMac, let url = node.url else { return [] }
            return [url]
        }
        return selectedContentItems.map(\.url)
    }

    func targetItems(_ sender: Any?) -> [FileItem] {
        targetURLs(sender).compactMap(knownItem(for:))
    }

    /// The item for `url`, from what's already loaded when possible (no disk access), otherwise read
    /// from disk (for example a folder in the navigation tree).
    func knownItem(for url: URL) -> FileItem? {
        if let item = itemsByPath[Self.itemKey(url)] { return item }
        return url.scheme == ArchiveService.entryScheme ? nil : FileItem(url: url)
    }

    /// The key of `itemsByPath`. Archive entries all have an empty path, so theirs is the whole address.
    static func itemKey(_ url: URL) -> String { url.scheme == ArchiveService.entryScheme ? url.absoluteString : url.path }

    /// Where Paste puts things: a folder you right-clicked, the tree's folder when it has focus, or the current folder.
    func pasteDestination(_ sender: Any?) -> URL? {
        if let item = sender as? NSMenuItem, let urls = item.representedObject as? [URL] {
            guard urls.count == 1, let folder = knownItem(for: urls[0])?.folderURL else { return nil }
            return folder
        }
        if navigationPane.hasFocus, let url = navigationPane.selectedURL { return url }
        return location.folderURL
    }

    /// Uses only string comparisons and cached lists, because it runs for every selected item each
    /// time the selection changes (Select All in a folder of 10,000 files).
    private func isRemovable(_ url: URL) -> Bool {
        guard url.scheme != ArchiveService.entryScheme else { return false }
        let key = url.lexicalPathKey
        return key != FileManager.homePathKey && key != FileManager.trashPathKey && !url.isVolumeRoot
    }

    private func hasRealFiles(_ urls: [URL]) -> Bool {
        !urls.isEmpty && !urls.contains(where: { $0.scheme == ArchiveService.entryScheme })
    }

    // MARK: Validation

    /// `targets`: the command's targets when the caller already has them (the command bar checks
    /// several commands for the same selection).
    func canPerform(_ action: Selector?, sender: Any? = nil, targets precomputed: [URL]? = nil) -> Bool {
        guard let action else { return false }
        let targets = precomputed ?? targetURLs(sender)
        switch action {
        case #selector(openSelection(_:)):
            return !targets.isEmpty
        case #selector(copy(_:)), #selector(copyAsPath(_:)), #selector(showInFinder(_:)):
            return hasRealFiles(targets)
        case #selector(cut(_:)), #selector(moveToTrash(_:)), #selector(deletePermanently(_:)):
            return !targets.isEmpty && targets.allSatisfy(isRemovable)
        case #selector(duplicate(_:)):
            return location.folderURL != nil && !targets.isEmpty && targets.allSatisfy(isRemovable)
        case #selector(paste(_:)):
            guard let dest = pasteDestination(sender), !dest.isTrashFolder else { return false }
            return FileClipboard.shared.hasFiles
        case #selector(pasteAlias(_:)):
            guard let dest = pasteDestination(sender), !dest.isTrashFolder else { return false }
            return FileClipboard.shared.hasFiles && !FileClipboard.shared.isCut
        case #selector(renameSelection(_:)):
            return !navigationPane.hasFocus && !location.isTrash && presenter != nil && !(presenter?.selectedItems.isEmpty ?? true)
                && (presenter?.selectedItems.allSatisfy { isRemovable($0.url) } ?? false)
        case #selector(newFolder(_:)), #selector(newTextDocument(_:)), #selector(newFromTemplate(_:)):
            return location.folderURL != nil && !location.isTrash
        case #selector(emptyTrash(_:)):
            return !TrashService.shared.isEmpty
        case #selector(putBackSelection(_:)):
            return hasRealFiles(targets) && targets.allSatisfy { $0.parentFolder.isTrashFolder }
        case #selector(toggleFinderTag(_:)), #selector(editFinderTags(_:)), #selector(clearFinderTags(_:)):
            return true
        case #selector(openTemplatesFolder(_:)):
            return true
        case #selector(compressToZip(_:)), #selector(compressWithFormat(_:)), #selector(addToArchive(_:)):
            let real = (sender as? NSMenuItem)?.representedObject as? ([URL], ArchiveFormat)
            let urls = real?.0 ?? targets
            return hasRealFiles(urls) && Set(urls.map { $0.parentFolder.pathKey }).count == 1 && urls.allSatisfy(isRemovable)
        case #selector(extractAll(_:)), #selector(extractHere(_:)), #selector(extractToFolder(_:)):
            return targets.count == 1 && knownItem(for: targets[0])?.isSupportedArchive == true
        case #selector(extractArchiveEntry(_:)):
            return targets.count == 1 && targets[0].scheme == ArchiveService.entryScheme
        case #selector(createAlias(_:)):
            return location.folderURL != nil && hasRealFiles(targets)
        case #selector(sendToDesktop(_:)):
            return hasRealFiles(targets)
        case #selector(sendToVolume(_:)):
            return true
        case #selector(rotateImageRight(_:)), #selector(rotateImageLeft(_:)):
            return hasRealFiles(targets) && targets.allSatisfy { ImageRotator.canRotate(knownItem(for: $0)?.contentType) }
        case #selector(setDesktopWallpaper(_:)):
            return targets.count == 1 && targets[0].scheme != ArchiveService.entryScheme && knownItem(for: targets[0])?.isImageFile == true
        case #selector(toggleFavorite(_:)):
            return hasRealFiles(targets)
        case #selector(zoomInLayout(_:)), #selector(zoomOutLayout(_:)):
            return !location.isThisMac
        case #selector(openInNewTab(_:)):
            return Preferences.shared.enableTabs && hasRealFiles(targets) && targets.allSatisfy { knownItem(for: $0)?.isFolder == true }
        case #selector(openInNewWindow(_:)), #selector(togglePin(_:)):
            return hasRealFiles(targets) && targets.allSatisfy { knownItem(for: $0)?.isFolder == true }
        case #selector(openInTerminal(_:)):
            return terminalFolder(sender) != nil
        case #selector(showProperties(_:)):
            return hasRealFiles(targets) || location.scopeURL != nil
        case #selector(ejectVolume(_:)):
            return targets.count == 1 && targets[0].isVolumeRoot && targets[0].pathKey != "/"
        case #selector(goBackAction(_:)):
            return history.canGoBack
        case #selector(goForwardAction(_:)):
            return history.canGoForward
        case #selector(goUpAction(_:)):
            return parentLocation(of: location) != nil
        case #selector(selectNone(_:)), #selector(invertSelection(_:)):
            return presenter != nil && !items.isEmpty
        case #selector(focusSearch(_:)):
            return location.scopeURL != nil
        case #selector(quickLook(_:)):
            return !selectedContentItems.isEmpty
        default:
            return true
        }
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        switch menuItem.action {
        case #selector(setViewModeFromMenu(_:)):
            menuItem.state = ViewMode.allCases.indices.contains(menuItem.tag) && ViewMode.allCases[menuItem.tag] == viewSettings.viewMode ? .on : .off
            return !location.isThisMac
        case #selector(sortByFromMenu(_:)):
            menuItem.state = SortKey.allCases.indices.contains(menuItem.tag) && SortKey.allCases[menuItem.tag] == viewSettings.sort.key ? .on : .off
            return !location.isThisMac
        case #selector(groupByFromMenu(_:)):
            menuItem.state = GroupKey.allCases.indices.contains(menuItem.tag) && GroupKey.allCases[menuItem.tag] == viewSettings.groupBy ? .on : .off
            return !location.isThisMac
        case #selector(setSortAscending(_:)):
            menuItem.state = viewSettings.sort.ascending ? .on : .off
            return !location.isThisMac
        case #selector(setSortDescending(_:)):
            menuItem.state = viewSettings.sort.ascending ? .off : .on
            return !location.isThisMac
        case #selector(toggleNavigationPane(_:)):
            menuItem.state = navigationSplitItem.isCollapsed ? .off : .on
            return true
        case #selector(togglePreviewPane(_:)):
            menuItem.state = (!previewSplitItem.isCollapsed && sidePaneMode == .preview) ? .on : .off
            return true
        case #selector(toggleDetailsPane(_:)):
            menuItem.state = (!previewSplitItem.isCollapsed && sidePaneMode == .details) ? .on : .off
            return true
        case #selector(toggleFileExtensions(_:)):
            menuItem.state = Preferences.shared.showExtensions ? .on : .off
            return true
        case #selector(toggleHiddenItems(_:)):
            menuItem.state = Preferences.shared.showHidden ? .on : .off
            return true
        case #selector(toggleOption(_:)):
            guard let raw = menuItem.representedObject as? String, let option = FolderOption(rawValue: raw) else { return false }
            menuItem.state = Preferences.shared[option] ? .on : .off
            return true
        case #selector(togglePin(_:)):
            let urls = targetURLs(menuItem)
            menuItem.title = !urls.isEmpty && urls.allSatisfy(Preferences.shared.isPinned)
                ? String(localized: "Unpin from Quick access")
                : String(localized: "Pin to Quick access")
            return canPerform(menuItem.action, sender: menuItem)
        case #selector(toggleFavorite(_:)):
            let urls = targetURLs(menuItem)
            menuItem.title = !urls.isEmpty && urls.allSatisfy(Preferences.shared.isFavorite)
                ? String(localized: "Remove from Favorites")
                : String(localized: "Add to Favorites")
            return canPerform(menuItem.action, sender: menuItem)
        default:
            return canPerform(menuItem.action, sender: menuItem)
        }
    }

    // MARK: Open

    func open(_ items: [FileItem], inNewTab: Bool = false) {
        // Entries inside an archive view: folders open as archive locations, files are extracted
        // (one run of password prompts for all of them) and opened.
        let entries = items.filter(\.isArchiveEntry).compactMap { ArchiveService.parseEntryURL($0.url) }
        if !entries.isEmpty {
            let folders = entries.filter(\.isDirectory).map { Location.archive(url: $0.archive, innerPath: $0.innerPath) }
            if folders.count == 1, entries.count == 1, !inNewTab {
                navigate(to: folders[0])
            } else {
                for folder in folders { AppDelegate.shared.openTab(folder, from: view.window) }
            }
            openArchiveEntries(entries.filter { !$0.isDirectory }.map { ($0.archive, $0.innerPath) })
            return
        }

        // Opening a supported archive (.zip, .tar, .tar.gz, .tar.bz2, .tar.xz) browses inside it as a folder.
        if items.count == 1, items[0].isSupportedArchive {
            let target = Location.archive(url: items[0].url, innerPath: "")
            if inNewTab {
                AppDelegate.shared.openTab(target, from: view.window)
            } else {
                navigate(to: target)
            }
            return
        }

        let folders = items.compactMap(\.folderURL)
        let files = items.filter { !$0.isFolder }.map(\.url)
        for file in files {
            NSWorkspace.shared.open(file)
            if Preferences.shared[.showRecentFiles] { RecentItems.shared.recordFileOpen(file) }
        }
        if !inNewTab, Preferences.shared[.openFoldersInNewWindow] {
            // "Open each folder in its own window".
            for folder in folders { AppDelegate.shared.openWindow(.folder(folder)) }
        } else if inNewTab || folders.count > 1 {
            for folder in folders { AppDelegate.shared.openTab(.folder(folder), from: view.window) }
        } else if let folder = folders.first {
            navigate(to: .folder(folder))
        }
    }

    /// Extracts each entry into the preview folder and opens it. Entries of one archive go one after
    /// another in one background task, so an encrypted archive asks for its password once.
    private func openArchiveEntries(_ entries: [(archive: URL, innerPath: String)]) {
        let window = view.window
        let byArchive = Dictionary(grouping: entries, by: { $0.archive.lexicalPathKey })
        for group in byArchive.values {
            let archive = group[0].archive
            let paths = group.map(\.innerPath)
            FileOperationService.shared.withArchivePassword(archive: archive, work: { () -> [Result<URL, Error>] in
                // A password prompt starts the list again; entries before it are simply extracted anew.
                try paths.map { path in
                    do {
                        return .success(try ArchiveService.extractSingleEntry(archive: archive, innerPath: path))
                    } catch let error as ArchiveError {
                        if case .passwordRequired = error { throw error }
                        return .failure(error)
                    } catch let error as CocoaError where error.code == .userCancelled {
                        throw error
                    } catch {
                        return .failure(error)
                    }
                }
            }) { result in
                switch result {
                case .success(let results):
                    var firstFailure: (name: String, error: Error)?
                    for (path, outcome) in zip(paths, results) {
                        switch outcome {
                        case .success(let extracted):
                            NSWorkspace.shared.open(extracted)
                        case .failure(let error):
                            if firstFailure == nil { firstFailure = ((path as NSString).lastPathComponent, error) }
                        }
                    }
                    if let firstFailure {
                        FileOperationService.shared.showAlert(
                            message: String(localized: "Arbor couldn't extract “\(firstFailure.name)”."),
                            info: (firstFailure.error as? ArchiveError)?.errorDescription, window: window)
                    }
                case .failure(let error):
                    guard (error as? CocoaError)?.code != .userCancelled else { return }
                    FileOperationService.shared.showAlert(
                        message: String(localized: "Arbor couldn't extract “\((paths[0] as NSString).lastPathComponent)”."),
                        info: (error as? ArchiveError)?.errorDescription, window: window)
                }
            }
        }
    }

    @objc func openSelection(_ sender: Any?) {
        open(targetItems(sender))
    }

    @objc func openInNewTab(_ sender: Any?) {
        for folder in targetItems(sender).compactMap(\.folderURL) {
            AppDelegate.shared.openTab(.folder(folder), from: view.window)
        }
    }

    @objc func openInNewWindow(_ sender: Any?) {
        for folder in targetItems(sender).compactMap(\.folderURL) {
            AppDelegate.shared.openWindow(.folder(folder))
        }
    }

    @objc func openWithApplication(_ sender: NSMenuItem) {
        guard let info = sender.representedObject as? [URL], let app = info.first else { return }
        NSWorkspace.shared.open(Array(info.dropFirst()), withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration())
    }

    @objc func showOpenWithPicker(_ sender: Any?) {
        let urls = targetURLs(sender).filter { $0.scheme != ArchiveService.entryScheme }
        OpenWithPickerWindowController.present(for: urls, over: view.window, isFolder: isKnownFolder)
    }

    /// ⌥-double-click on a folder: open it in the app pinned first for folders, or browse into it.
    func openFolderInPinnedApp(_ item: FileItem) {
        let pinned = OpenWithService.pins.apps(.pinned, for: OpenWithTypeKey.folder).lazy.compactMap(OpenWithService.resolve).first
        guard let folder = item.folderURL, let app = pinned else { return open([item]) }
        NSWorkspace.shared.open([folder], withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration())
    }

    @objc func runService(_ sender: NSMenuItem) {
        guard let payload = sender.representedObject as? ([URL], FileService) else { return }
        if !MacServices.perform(payload.1, with: payload.0) {
            FileOperationService.shared.showAlert(message: String(localized: "Arbor couldn't run “\(payload.1.title)”."), info: nil, window: view.window)
        }
    }

    // MARK: Clipboard

    @objc func copy(_ sender: Any?) {
        FileClipboard.shared.write(targetURLs(sender), cut: false)
    }

    @objc func cut(_ sender: Any?) {
        FileClipboard.shared.write(targetURLs(sender), cut: true)
    }

    @objc func paste(_ sender: Any?) {
        guard let destination = pasteDestination(sender) else { return }
        let urls = FileClipboard.shared.fileURLs
        guard !urls.isEmpty else { return }
        let isCut = FileClipboard.shared.isCut
        FileOperationService.shared.transfer(urls, to: destination, move: isCut, window: view.window) { [weak self] created in
            if isCut, !created.isEmpty { FileClipboard.shared.clearAfterMove() }
            self?.selectAfterOperation(created, in: destination)
        }
    }

    /// Explorer's "Paste shortcut": creates Finder-compatible aliases for copied clipboard items.
    @objc func pasteAlias(_ sender: Any?) {
        guard let destination = pasteDestination(sender), !FileClipboard.shared.isCut else { return }
        let urls = FileClipboard.shared.fileURLs
        guard !urls.isEmpty else { return }
        let created = urls.compactMap { FileOperationService.shared.createAlias(for: $0, in: destination, window: view.window) }
        if !created.isEmpty { selectAfterOperation(created, in: destination) }
    }

    @objc func duplicate(_ sender: Any?) {
        guard let folder = location.folderURL else { return }
        FileOperationService.shared.transfer(targetURLs(sender), to: folder, move: false, window: view.window) { [weak self] created in
            self?.selectAfterOperation(created, in: folder)
        }
    }

    /// Explorer's "Copy as path": each path in quotes, one per line.
    @objc func copyAsPath(_ sender: Any?) {
        let urls = targetURLs(sender)
        guard !urls.isEmpty else { return }
        FileClipboard.shared.copyText(urls.map { "\"\($0.path)\"" }.joined(separator: "\n"))
    }

    // MARK: Rename

    @objc func renameSelection(_ sender: Any?) {
        // Every way in (F2, command bar, menus) gets the same check: not in the Trash, not in an
        // archive, not while the tree has focus.
        guard canPerform(#selector(renameSelection(_:))), let presenter, let first = presenter.selectedItems.first else { return }
        renameBatch = presenter.selectedItems.count > 1 ? presenter.selectedItems : []
        presenter.beginRename(first.url)
    }

    /// Commits an inline rename (single or Explorer-style batch).
    func commitRename(of item: FileItem, to typedName: String) -> Bool {
        let showExtensions = Preferences.shared.showExtensions
        var newName = typedName.trimmingCharacters(in: .whitespacesAndNewlines)
        if item.hidesExtension(showExtensions: showExtensions) {
            newName = NameGenerator.join(newName, item.fileExtension)
        }

        let batch = renameBatch
        renameBatch = []
        if batch.count > 1, batch.contains(item) {
            let base = NameGenerator.split(newName, isFolder: item.isFolder).base
            let renamed = FileOperationService.shared.batchRename(batch.map(\.url), base: base, window: view.window)
            applyLocalRenames(renamed)
            return !renamed.isEmpty
        }

        // Explorer warns only when the extension was visible (and so editable) and actually changed.
        if !item.isFolder, !item.hidesExtension(showExtensions: showExtensions) {
            let oldExtension = item.fileExtension.lowercased()
            let newExtension = NameGenerator.split(newName, isFolder: false).ext?.lowercased() ?? ""
            if oldExtension != newExtension, !confirmExtensionChange() {
                return false
            }
        }

        guard let renamed = FileOperationService.shared.rename(item.url, to: newName, window: view.window) else { return false }
        applyLocalRenames([(from: item.url, to: renamed)])
        return true
    }

    private func confirmExtensionChange() -> Bool {
        let alert = NSAlert()
        alert.messageText = String(localized: "Rename")
        alert.informativeText = String(localized: "If you change a file name extension, the file might become unusable.\n\nAre you sure you want to change it?")
        alert.alertStyle = .warning
        alert.addButton(withTitle: String(localized: "Yes"))
        alert.addButton(withTitle: String(localized: "No"))
        return alert.runModal() == .alertFirstButtonReturn
    }

    // MARK: Delete

    @objc func moveToTrash(_ sender: Any?) {
        let urls = targetURLs(sender).filter { isRemovable($0) }
        guard !urls.isEmpty else { return }
        if location.isTrash || urls.allSatisfy({ $0.parentFolder.isTrashFolder }) {
            deletePermanently(sender)
            return
        }
        guard proceedWithDelete(urls, sender: sender, permanently: false) else { return }
        selectNeighbor(afterRemoving: urls)
        FileOperationService.shared.trash(urls, window: view.window)
    }

    @objc func deletePermanently(_ sender: Any?) {
        let urls = targetURLs(sender).filter { isRemovable($0) }
        guard !urls.isEmpty else { return }
        guard proceedWithDelete(urls, sender: sender, permanently: true) else { return }
        selectNeighbor(afterRemoving: urls)
        FileOperationService.shared.deletePermanently(urls, window: view.window)
    }

    /// Delete on a pinned Quick access folder in the tree unpins it, as in Explorer; the folder itself
    /// stays. Deleting a standard folder (Documents, Desktop, Applications…) asks first.
    private func proceedWithDelete(_ urls: [URL], sender: Any?, permanently: Bool) -> Bool {
        // Same rule as `targetURLs`: a context-menu item names its targets; otherwise a focused tree does.
        let fromMenu = (sender as? NSMenuItem)?.representedObject is [URL]
        let fromTree = !fromMenu && navigationPane.hasFocus
        switch DeletePlan.decide(urls: urls, treeNodeKind: fromTree ? navigationPane.selectedNode?.kind : nil, isProtected: DragDrop.isProtected) {
        case .unpin(let folder):
            Preferences.shared.unpin(folder)
            return false
        case .confirm(let protected):
            return confirmDeletingStandardFolders(protected, permanently: permanently)
        case .proceed:
            return true
        }
    }

    private func confirmDeletingStandardFolders(_ folders: [URL], permanently: Bool) -> Bool {
        let alert = NSAlert()
        alert.alertStyle = .warning
        if folders.count == 1 {
            let name = Location.displayName(of: folders[0])
            alert.messageText = permanently
                ? String(localized: "Are you sure you want to permanently delete “\(name)”?")
                : String(localized: "Are you sure you want to move “\(name)” to the Trash?")
            alert.informativeText = String(localized: "“\(name)” is a standard folder that macOS and your apps use.")
        } else {
            alert.messageText = permanently
                ? String(localized: "Are you sure you want to permanently delete these \(folders.count) standard folders?")
                : String(localized: "Are you sure you want to move these \(folders.count) standard folders to the Trash?")
            alert.informativeText = folders.map { Location.displayName(of: $0) }.joined(separator: ", ")
        }
        alert.addButton(withTitle: permanently ? String(localized: "Delete") : String(localized: "Move to Trash"))
        alert.addButton(withTitle: String(localized: "Cancel"))
        // Cancel is the default, so a stray Return keeps the folder.
        alert.buttons[0].keyEquivalent = ""
        alert.buttons[1].keyEquivalent = "\r"
        return alert.runModal() == .alertFirstButtonReturn
    }

    /// After deleting, Explorer selects the next item so you can keep going with the keyboard.
    private func selectNeighbor(afterRemoving urls: [URL]) {
        let removed = Set(urls.map(\.pathKey))
        guard let lastIndex = items.lastIndex(where: { removed.contains($0.url.pathKey) }) else { return }
        let after = items[(lastIndex + 1)...].first { !removed.contains($0.url.pathKey) }
        let before = items[..<lastIndex].last { !removed.contains($0.url.pathKey) }
        if let next = after ?? before { setPendingSelection([next.url]) }
    }

    // MARK: New

    @objc func newFolder(_ sender: Any?) {
        guard canPerform(#selector(newFolder(_:))), let folder = location.folderURL,
              let created = FileOperationService.shared.newFolder(in: folder, window: view.window) else { return }
        presenter?.focusContent()
        selectAfterOperation([created], in: folder, rename: created)
    }

    @objc func newTextDocument(_ sender: Any?) {
        guard canPerform(#selector(newTextDocument(_:))), let folder = location.folderURL,
              let created = FileOperationService.shared.newTextDocument(in: folder, window: view.window) else { return }
        presenter?.focusContent()
        selectAfterOperation([created], in: folder, rename: created)
    }

    @objc func newFromTemplate(_ sender: NSMenuItem) {
        guard canPerform(#selector(newFromTemplate(_:))), let folder = location.folderURL,
              let template = sender.representedObject as? NewItemTemplate,
              let created = FileOperationService.shared.newFile(from: template, in: folder, window: view.window) else { return }
        presenter?.focusContent()
        selectAfterOperation([created], in: folder, rename: created)
    }

    @objc func openTemplatesFolder(_ sender: Any?) {
        let folder = NewItemTemplates.templatesFolderURL
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        navigate(to: .folder(folder))
    }

    // MARK: Archives (ZIP / TAR)

    @objc func compressToZip(_ sender: Any?) {
        let urls = targetURLs(sender)
        guard let folder = urls.first?.parentFolder else { return }
        FileOperationService.shared.compress(urls, format: .zip, window: view.window) { [weak self] archive in
            guard let archive else { return }
            self?.selectAfterOperation([archive], in: folder, rename: archive)
        }
    }

    @objc func addToArchive(_ sender: Any?) {
        let urls = targetURLs(sender)
        guard !urls.isEmpty, let options = CompressWindowController.run(for: urls) else { return }
        let destFolder = options.destinationFolder
        FileOperationService.shared.compress(urls, options: options, window: view.window) { [weak self] archive in
            guard let archive else { return }
            self?.selectAfterOperation([archive], in: destFolder)
        }
    }

    @objc func compressWithFormat(_ sender: NSMenuItem) {
        guard let payload = sender.representedObject as? ([URL], ArchiveFormat),
              let folder = payload.0.first?.parentFolder else { return }
        FileOperationService.shared.compress(payload.0, format: payload.1, window: view.window) { [weak self] archive in
            guard let archive else { return }
            self?.selectAfterOperation([archive], in: folder, rename: archive)
        }
    }

    @objc func extractAll(_ sender: Any?) {
        guard let archive = targetURLs(sender).first else { return }
        FileOperationService.shared.extract(archive, to: nil, createSubfolder: true, window: view.window) { [weak self] folder in
            guard let folder else { return }
            self?.selectAfterOperation([folder], in: archive.parentFolder)
        }
    }

    @objc func extractHere(_ sender: Any?) {
        guard let archive = targetURLs(sender).first else { return }
        FileOperationService.shared.extract(archive, to: archive.parentFolder, createSubfolder: false, window: view.window) { [weak self] _ in
            self?.reload()
        }
    }

    @objc func extractToFolder(_ sender: Any?) {
        guard let archive = targetURLs(sender).first else { return }
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.directoryURL = archive.parentFolder
        panel.prompt = String(localized: "Extract")
        panel.message = String(localized: "Choose a destination folder for “\(archive.lastPathComponent)”")
        guard panel.runModal() == .OK, let dest = panel.url else { return }
        FileOperationService.shared.extract(archive, to: dest, createSubfolder: true, window: view.window) { [weak self] folder in
            guard let folder else { return }
            self?.selectAfterOperation([folder], in: dest)
        }
    }

    @objc func extractArchiveEntry(_ sender: Any?) {
        guard let url = targetURLs(sender).first,
              let parsed = ArchiveService.parseEntryURL(url) else { return }
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.directoryURL = parsed.archive.parentFolder
        panel.prompt = String(localized: "Extract")
        guard panel.runModal() == .OK, let dest = panel.url else { return }
        FileOperationService.shared.extractArchiveEntry(archive: parsed.archive, innerPath: parsed.innerPath, to: dest, window: view.window) { _ in }
    }

    // MARK: Aliases, Send to, Image Actions, Favorites, Zoom

    @objc func createAlias(_ sender: Any?) {
        guard let folder = location.folderURL else { return }
        let created = targetURLs(sender).compactMap { FileOperationService.shared.createAlias(for: $0, in: folder, window: view.window) }
        if !created.isEmpty { selectAfterOperation(created, in: folder) }
    }

    @objc func sendToDesktop(_ sender: Any?) {
        guard let desktop = FileManager.default.userFolderURL(.desktopDirectory) else { return }
        for url in targetURLs(sender) {
            _ = FileOperationService.shared.createAlias(for: url, in: desktop, window: view.window)
        }
    }

    @objc func sendToVolume(_ sender: NSMenuItem) {
        guard let payload = sender.representedObject as? ([URL], URL) else { return }
        FileOperationService.shared.transfer(payload.0, to: payload.1, move: false, window: view.window)
    }

    @objc func rotateImageRight(_ sender: Any?) { rotateImages(targetURLs(sender), degrees: 90) }
    @objc func rotateImageLeft(_ sender: Any?) { rotateImages(targetURLs(sender), degrees: 270) }

    /// Lossless where the format allows (see `ImageRotator`), undoable, and errors are shown.
    private func rotateImages(_ urls: [URL], degrees: Int) {
        guard !urls.isEmpty else { return }
        let title = degrees == 90 ? String(localized: "Rotate right") : String(localized: "Rotate left")
        FileOperationService.shared.run(urls.map { .rotate($0, degrees: degrees) }, actionName: title, progressTitle: title,
                                        window: view.window, continueOnError: true)
    }

    @objc func setDesktopWallpaper(_ sender: Any?) {
        guard let url = targetURLs(sender).first, let screen = view.window?.screen ?? NSScreen.main else { return }
        do {
            try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [:])
        } catch {
            FileOperationService.shared.present(error, window: view.window)
        }
    }

    @objc func toggleFavorite(_ sender: Any?) {
        for url in targetURLs(sender) {
            Preferences.shared.toggleFavorite(url)
        }
    }

    private static let zoomOrder: [ViewMode] = [.details, .list, .smallIcons, .mediumIcons, .largeIcons, .extraLargeIcons]

    @objc func zoomInLayout(_ sender: Any?) {
        guard !location.isThisMac else { return }
        let idx = Self.zoomOrder.firstIndex(of: viewSettings.viewMode) ?? 0
        if idx + 1 < Self.zoomOrder.count { setViewMode(Self.zoomOrder[idx + 1]) }
    }

    @objc func zoomOutLayout(_ sender: Any?) {
        guard !location.isThisMac else { return }
        let idx = Self.zoomOrder.firstIndex(of: viewSettings.viewMode) ?? 0
        if idx > 0 { setViewMode(Self.zoomOrder[idx - 1]) }
    }

    // MARK: Elsewhere

    private func terminalFolder(_ sender: Any?) -> URL? {
        let targets = targetItems(sender)
        if targets.count == 1, let folder = targets[0].folderURL { return folder }
        if let item = sender as? NSMenuItem, item.representedObject != nil { return nil }
        return location.folderURL
    }

    @objc func openInTerminal(_ sender: Any?) {
        guard let folder = terminalFolder(sender),
              let terminal = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Terminal") else { return }
        NSWorkspace.shared.open([folder], withApplicationAt: terminal, configuration: NSWorkspace.OpenConfiguration())
    }

    @objc func showInFinder(_ sender: Any?) {
        let urls = targetURLs(sender)
        NSWorkspace.shared.activateFileViewerSelecting(urls.isEmpty ? [location.scopeURL].compactMap { $0 } : urls)
    }

    @objc func showProperties(_ sender: Any?) {
        var urls = targetURLs(sender)
        if urls.isEmpty, let folder = location.scopeURL { urls = [folder] }
        guard !urls.isEmpty else { return }
        // From the loaded listing; only an item that isn't listed (the tree's folder) is read from disk.
        PropertiesWindowController.show(for: urls, knownItems: urls.compactMap(knownItem(for:)))
    }

    @objc func togglePin(_ sender: Any?) {
        let folders = targetItems(sender).compactMap(\.folderURL)
        guard !folders.isEmpty else { return }
        if folders.allSatisfy(Preferences.shared.isPinned) {
            folders.forEach(Preferences.shared.unpin)
        } else {
            folders.forEach(Preferences.shared.pin)
        }
    }

    @objc func ejectVolume(_ sender: Any?) {
        guard let volume = targetURLs(sender).first else { return }
        // In the background: a busy disk or a stuck share can take a long time to let go, and the
        // windows must keep working meanwhile.
        statusBar.setBusy(true)
        FileManager.default.unmountVolume(at: volume, options: [.allPartitionsAndEjectDisk]) { [weak self] error in
            DispatchQueue.main.async {
                self?.statusBar.setBusy(false)
                if let error {
                    FileOperationService.shared.present(error, window: self?.view.window)
                } else {
                    NotificationCenter.default.post(name: .arborVolumesChanged, object: nil)
                }
            }
        }
    }

    // MARK: Network

    /// Finder's ⌘K: connect once and open the share.
    @objc func connectToServer(_ sender: Any?) {
        guard let answer = ConnectToServerDialog.run(mapping: false) else { return }
        connect(to: answer.url, remember: answer.remember, reconnect: answer.reconnect)
    }

    /// Explorer's "Map network drive": connect and keep the server on This Mac.
    @objc func mapNetworkDrive(_ sender: Any?) {
        guard let answer = ConnectToServerDialog.run(mapping: true) else { return }
        connect(to: answer.url, remember: answer.remember, reconnect: answer.reconnect)
    }

    func connect(to url: URL, remember: Bool, reconnect: Bool) {
        switch NetworkLocations.mounting(for: url) {
        case .openInApp:
            NSWorkspace.shared.open(url)
            return
        case .unsupported:
            FileOperationService.shared.showAlert(
                message: String(localized: "Arbor couldn't connect to “\(url.absoluteString)”."),
                info: String(localized: "This Mac can't connect to this kind of server."), window: view.window)
            return
        case .mount:
            break
        }
        statusBar.setBusy(true)
        NetworkLocations.connect(url) { [weak self] result in
            guard let self else { return }
            self.statusBar.setBusy(false)
            switch result {
            case .success(let mountPoint):
                // Kept on This Mac only once it has connected, so a mistyped address isn't saved.
                if remember { NetworkLocations.save(NetworkLocation(address: url.absoluteString, reconnectAtLaunch: reconnect)) }
                self.navigate(to: .folder(mountPoint))
            case .failure(let error as CocoaError) where error.code == .userCancelled:
                break
            case .failure(let error):
                FileOperationService.shared.present(error, window: self.view.window)
            }
        }
    }

    @objc func forgetNetworkLocation(_ sender: NSMenuItem) {
        guard let url = sender.representedObject as? URL else { return }
        NetworkLocations.forget(url.absoluteString)
    }

    @objc func connectNetworkLocation(_ sender: NSMenuItem) {
        guard let url = sender.representedObject as? URL else { return }
        connect(to: url, remember: false, reconnect: false)
    }

    // MARK: Selection

    @objc func selectNone(_ sender: Any?) {
        presenter?.selectNoItems()
    }

    @objc func invertSelection(_ sender: Any?) {
        presenter?.invertSelection()
    }

    // MARK: Navigation commands

    @objc func goBackAction(_ sender: Any?) { goBack() }
    @objc func goForwardAction(_ sender: Any?) { goForward() }
    @objc func goUpAction(_ sender: Any?) { goUp() }
    @objc func goToThisMac(_ sender: Any?) { navigate(to: .thisMac) }

    /// Go menu items carry the destination folder URL in `representedObject`.
    @objc func goToFolder(_ sender: NSMenuItem) {
        if let url = sender.representedObject as? URL { navigate(to: .folder(url)) }
    }

    @objc func goBackInHistory(_ sender: NSMenuItem) { goBack(steps: sender.tag) }
    @objc func goForwardInHistory(_ sender: NSMenuItem) { goForward(steps: sender.tag) }

    @objc func refresh(_ sender: Any?) {
        IconCache.invalidate()
        reload()
        navigationPane.refreshAllLoaded()
    }

    @objc func focusAddressBar(_ sender: Any?) {
        addressBar.beginEditing()
    }

    @objc func focusSearch(_ sender: Any?) {
        addressBar.focusSearch()
    }

    // MARK: View commands

    @objc func setViewModeFromMenu(_ sender: NSMenuItem) {
        guard ViewMode.allCases.indices.contains(sender.tag) else { return }
        setViewMode(ViewMode.allCases[sender.tag])
    }

    @objc func sortByFromMenu(_ sender: NSMenuItem) {
        guard SortKey.allCases.indices.contains(sender.tag) else { return }
        let key = SortKey.allCases[sender.tag]
        var sort = viewSettings.sort
        if sort.key == key { sort.ascending.toggle() } else { sort = SortOrder(key: key, ascending: key == .name || key == .type) }
        setSort(sort)
    }

    @objc func groupByFromMenu(_ sender: NSMenuItem) {
        guard GroupKey.allCases.indices.contains(sender.tag) else { return }
        setGroupBy(GroupKey.allCases[sender.tag])
    }

    @objc func setSortAscending(_ sender: Any?) {
        setSort(SortOrder(key: viewSettings.sort.key, ascending: true))
    }

    @objc func setSortDescending(_ sender: Any?) {
        setSort(SortOrder(key: viewSettings.sort.key, ascending: false))
    }

    @objc func toggleNavigationPane(_ sender: Any?) {
        setNavigationPaneVisible(navigationSplitItem.isCollapsed)
    }

    @objc func togglePreviewPane(_ sender: Any?) {
        let isShowing = !previewSplitItem.isCollapsed && sidePaneMode == .preview
        setSidePane(isShowing ? .none : .preview)
    }

    @objc func toggleDetailsPane(_ sender: Any?) {
        let isShowing = !previewSplitItem.isCollapsed && sidePaneMode == .details
        setSidePane(isShowing ? .none : .details)
    }

    @objc func toggleFileExtensions(_ sender: Any?) {
        Preferences.shared.showExtensions.toggle()
    }

    @objc func toggleHiddenItems(_ sender: Any?) {
        Preferences.shared.showHidden.toggle()
    }

    /// View › Show items that flip one setting (`representedObject` is the option's raw value).
    @objc func toggleOption(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let option = FolderOption(rawValue: raw) else { return }
        Preferences.shared.toggle(option)
    }

    // MARK: Quick Look

    @objc func quickLook(_ sender: Any?) {
        guard let panel = QLPreviewPanel.shared() else { return }
        if QLPreviewPanel.sharedPreviewPanelExists(), panel.isVisible {
            panel.orderOut(nil)
        } else {
            panel.makeKeyAndOrderFront(nil)
        }
    }

    // MARK: Trash & Finder Tags

    @objc func goToTrash(_ sender: Any?) {
        navigate(to: .trash)
    }

    @objc func emptyTrash(_ sender: Any?) {
        TrashService.shared.emptyTrash(window: view.window)
    }

    @objc func putBackSelection(_ sender: Any?) {
        let urls = targetURLs(sender).filter { $0.parentFolder.isTrashFolder }
        guard !urls.isEmpty else { return }
        selectNeighbor(afterRemoving: urls)
        TrashService.shared.putBack(urls, window: view.window)
    }

    @objc func toggleFinderTag(_ sender: NSMenuItem) {
        guard let payload = sender.representedObject as? ([URL], FinderTag) else { return }
        FinderTags.toggle(payload.1, on: payload.0, window: view.window)
    }

    @objc func editFinderTags(_ sender: NSMenuItem) {
        let urls = targetURLs(sender)
        guard hasRealFiles(urls) else { return }
        // With several items selected, start from the tags they all share and apply only the changes,
        // so tags that only some of them have are never wiped.
        let currentLists = urls.map { FinderTags.tags(for: $0) }
        let existing = FinderTags.commonTags(currentLists)
        let alert = NSAlert()
        alert.messageText = String(localized: "Edit Tags")
        alert.informativeText = String(localized: "Enter tag names separated by commas (e.g. Work, Red, Finance):")
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        field.stringValue = existing.map(\.name).joined(separator: ", ")
        field.placeholderString = String(localized: "Work, Important, Red")
        alert.accessoryView = field
        alert.addButton(withTitle: String(localized: "Save"))
        alert.addButton(withTitle: String(localized: "Cancel"))
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let parsed = field.stringValue
            .split(separator: ",")
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { name -> FinderTag in
                if let match = existing.first(where: { $0.name.caseInsensitiveCompare(name) == .orderedSame }) {
                    return match
                }
                return FinderTag(name: name)
            }
        let updates = zip(urls, currentLists).map { url, current in
            (url: url, tags: FinderTags.updatedTags(current: current, common: existing, edited: parsed))
        }
        FinderTags.apply(updates, actionName: String(localized: "Edit Tags"), window: view.window)
    }

    @objc func clearFinderTags(_ sender: NSMenuItem) {
        let urls = targetURLs(sender)
        guard hasRealFiles(urls) else { return }
        FinderTags.clearTags(on: urls, window: view.window)
    }

    // MARK: Share

    func share(_ urls: [URL], from view: NSView) {
        guard !urls.isEmpty else { return }
        let picker = NSSharingServicePicker(items: urls)
        sharePicker = picker
        picker.show(relativeTo: view.bounds, of: view, preferredEdge: .minY)
    }
}
