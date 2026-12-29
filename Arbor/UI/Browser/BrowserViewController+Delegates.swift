import AppKit
import Quartz

// MARK: - Explorer keyboard map

extension BrowserViewController {
    /// Handles Explorer's keys before AppKit does. Returns true when the key was used.
    /// Called from the app-wide key monitor for the browser window that has focus.
    func handleKeyDown(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
        let responder = view.window?.firstResponder
        let editingText = responder is NSText
        // This Mac's page counts as focused when it (or nothing at all) has focus, never while a toolbar
        // button has it: with Full Keyboard Access, Space and the arrows belong to that button.
        let thisMacFocused = location.isThisMac && !editingText
            && ((responder as? NSView).map { $0.isDescendant(of: thisMacController.view) } ?? true)
        let inContent = presenter?.containsFirstResponder == true || thisMacFocused
        let code = event.keyCode

        // Keys that work everywhere, even while typing.
        switch (code, flags) {
        case (KeyCode.f3, []):
            focusSearch(nil)
            return true
        case (KeyCode.f4, []):
            focusAddressBar(nil)
            return true
        case (KeyCode.f5, []):
            refresh(nil)
            return true
        case (KeyCode.f6, []), (KeyCode.f6, [.shift]):
            // Dual pane: swap between the two file lists. Otherwise Explorer's F6: address bar →
            // navigation pane → file list (Shift+F6 goes the other way).
            if let controller = view.window?.windowController as? BrowserWindowController, controller.isDualPaneVisible {
                controller.focusOtherPane()
            } else {
                cycleFocus(backward: flags == [.shift])
            }
            return true
        default:
            break
        }
        guard !editingText else { return false }

        // Letter shortcuts go by the letter the keyboard layout types, not the key's position.
        if let letter = KeyCode.letter(of: event) {
            switch (letter, flags) {
            case ("x", [.command]):
                guard canPerform(#selector(cut(_:))) else { return false }
                cut(nil)
                return true
            case ("c", [.command]):
                guard canPerform(#selector(copy(_:))) else { return false }
                copy(nil)
                return true
            case ("v", [.command]):
                guard canPerform(#selector(paste(_:))) else { return false }
                paste(nil)
                return true
            case ("d", [.option]):
                focusAddressBar(nil)
                return true
            case ("p", [.option]):
                togglePreviewPane(nil)
                return true
            case ("p", [.option, .shift]):
                toggleDetailsPane(nil)
                return true
            case ("n", [.control, .shift]):
                guard canPerform(#selector(newFolder(_:))) else { return false }
                newFolder(nil)
                return true
            default:
                break
            }
        }

        if location.isThisMac, inContent, flags.isEmpty, thisMacController.handleNavigationKey(code) {
            return true
        }

        switch (code, flags) {
        case (KeyCode.escape, []):
            guard FileClipboard.shared.isCut else { return false }
            FileClipboard.shared.cancelCut()
        case (KeyCode.f2, []):
            guard canPerform(#selector(renameSelection(_:))) else { return false }
            renameSelection(nil)
        case (KeyCode.f4, [.option]):
            focusAddressBar(nil)
        case (KeyCode.left, [.option]):
            goBack()
        case (KeyCode.right, [.option]):
            goForward()
        case (KeyCode.up, [.option]):
            goUp()
        case (KeyCode.backspace, []):
            if Preferences.shared.backspaceGoesBack { goBack() } else { moveToTrash(nil) }
        case (KeyCode.forwardDelete, []):
            moveToTrash(nil)
        case (KeyCode.forwardDelete, [.shift]), (KeyCode.backspace, [.command, .option]):
            deletePermanently(nil)
        case (KeyCode.returnKey, []), (KeyCode.enter, []):
            if location.isThisMac, !navigationPane.hasFocus {
                thisMacController.openSelection()
            } else if inContent {
                open(selectedContentItems)
            } else if navigationPane.hasFocus {
                if location.isThisMac { thisMacController.focusContent() } else { presenter?.focusContent() }
            } else {
                return false
            }
        case (KeyCode.returnKey, [.option]):
            showProperties(nil)
        case (KeyCode.space, []) where inContent:
            if Date().timeIntervalSince(lastTypeSelect) < 1 { return false }  // part of type-to-select
            guard !selectedContentItems.isEmpty else { return false }
            quickLook(nil)
        case (KeyCode.home, []) where inContent, (KeyCode.home, [.shift]) where inContent:
            presenter?.moveSelection(.first, extend: flags == [.shift])
        case (KeyCode.end, []) where inContent, (KeyCode.end, [.shift]) where inContent:
            presenter?.moveSelection(.last, extend: flags == [.shift])
        case (KeyCode.pageUp, []) where inContent, (KeyCode.pageUp, [.shift]) where inContent:
            presenter?.moveSelection(.pageUp(page: 0), extend: flags == [.shift])
        case (KeyCode.pageDown, []) where inContent, (KeyCode.pageDown, [.shift]) where inContent:
            presenter?.moveSelection(.pageDown(page: 0), extend: flags == [.shift])
        case (KeyCode.f10, [.shift]) where inContent:
            showContextMenuForSelection()
        case (KeyCode.equal, [.command]), (KeyCode.equal, [.command, .shift]), (KeyCode.numpadPlus, [.command]):
            zoomInLayout(nil)
        case (KeyCode.minus, [.command]), (KeyCode.numpadMinus, [.command]):
            zoomOutLayout(nil)
        default:
            if flags == [.control, .shift], let index = KeyCode.digits.firstIndex(of: code) {
                setViewMode(ViewMode.allCases[index])
                return true
            }
            if inContent, flags.isSubset(of: [.shift]), let characters = event.characters, !characters.isEmpty,
               characters.unicodeScalars.allSatisfy({ CharacterSet.alphanumerics.union(.punctuationCharacters).contains($0) }) {
                // "When typing into list view: Automatically type into the Search Box".
                if Preferences.shared[.typeIntoSearchBox], location.scopeURL != nil {
                    addressBar.focusSearch()
                    if let editor = addressBar.searchField.currentEditor() as? NSTextView {
                        editor.selectedRange = NSRange(location: (editor.string as NSString).length, length: 0)
                        editor.insertText(characters, replacementRange: editor.selectedRange)
                    }
                    return true
                }
                if location.isThisMac {
                    thisMacController.typeSelect(characters)
                    return true
                }
                lastTypeSelect = Date()
            }
            return false
        }
        return true
    }
}

// MARK: - F6, Shift+F10 and ⌘-scroll

/// The parts of a window F6 moves between, in Explorer's order.
enum FocusArea: CaseIterable {
    case addressBar, navigationPane, content

    /// The next area after `current`, skipping ones that can't take focus now.
    static func next(after current: FocusArea?, backward: Bool, available: Set<FocusArea>) -> FocusArea? {
        let order = backward ? allCases.reversed() : allCases
        guard let current, let start = order.firstIndex(of: current) else { return order.first { available.contains($0) } }
        for step in 1...order.count {
            let area = order[(start + step) % order.count]
            if available.contains(area) { return area }
        }
        return nil
    }
}

extension BrowserViewController {
    var focusedArea: FocusArea? {
        if navigationPane.hasFocus { return .navigationPane }
        if let responder = view.window?.firstResponder as? NSView, responder.isDescendant(of: addressBar) { return .addressBar }
        if presenter?.containsFirstResponder == true { return .content }
        if location.isThisMac, let responder = view.window?.firstResponder as? NSView, responder.isDescendant(of: thisMacController.view) { return .content }
        return nil
    }

    func cycleFocus(backward: Bool) {
        var available: Set<FocusArea> = [.addressBar, .content]
        if !navigationSplitItem.isCollapsed { available.insert(.navigationPane) }
        switch FocusArea.next(after: focusedArea, backward: backward, available: available) {
        case .addressBar: focusAddressBar(nil)
        case .navigationPane: view.window?.makeFirstResponder(navigationPane.outlineView)
        case .content:
            if location.isThisMac { thisMacController.focusContent() } else { presenter?.focusContent() }
        case nil: break
        }
    }

    /// Shift+F10: the full right-click menu for the selection (never the short one), opened at the
    /// selected item (or at the top left of the view for the folder's own menu), as in Explorer.
    func showContextMenuForSelection() {
        guard let presenter else { return }
        let items = presenter.selectedItems
        let menu = items.isEmpty ? fullBackgroundMenu() : fullItemMenu(for: items)
        let rect = items.isEmpty ? nil : presenter.selectionRect()
        let point = rect.map { NSPoint(x: $0.minX + 24, y: $0.midY) } ?? NSPoint(x: 24, y: presenter.view.bounds.maxY - 24)
        DispatchQueue.main.async { menu.popUp(positioning: nil, at: point, in: presenter.view) }
    }

    /// Explorer's Ctrl+mouse wheel (⌘ on the Mac, where Control+scroll zooms the screen): changes the
    /// layout step by step. A trackpad sends many small deltas, so they're added up first.
    func handleZoomScroll(_ event: NSEvent) -> Bool {
        guard let presenter, !location.isThisMac,
              presenter.view.bounds.contains(presenter.view.convert(event.locationInWindow, from: nil)) else { return false }
        if event.phase == .began || (event.phase.isEmpty && event.momentumPhase.isEmpty && !event.hasPreciseScrollingDeltas) {
            zoomScrollAccumulator = 0
        }
        guard event.momentumPhase.isEmpty else { return true }  // ignore the trackpad's coasting
        zoomScrollAccumulator += event.scrollingDeltaY
        let step: CGFloat = event.hasPreciseScrollingDeltas ? 40 : 0.5
        if zoomScrollAccumulator >= step {
            zoomScrollAccumulator = 0
            zoomInLayout(nil)
        } else if zoomScrollAccumulator <= -step {
            zoomScrollAccumulator = 0
            zoomOutLayout(nil)
        }
        return true
    }
}

// MARK: - Folder view

extension BrowserViewController: ItemPresenterDelegate {
    func presenterSelectionDidChange(_ presenter: ItemPresenter) {
        selectionDidChange()
    }

    func presenter(_ presenter: ItemPresenter, open items: [FileItem]) {
        open(items)
    }

    func presenter(_ presenter: ItemPresenter, openInNewTab items: [FileItem]) {
        open(items, inNewTab: true)
    }

    func presenter(_ presenter: ItemPresenter, openWithPinnedApp folder: FileItem) {
        openFolderInPinnedApp(folder)
    }

    func presenter(_ presenter: ItemPresenter, menuFor items: [FileItem]) -> NSMenu? {
        itemMenu(for: items)
    }

    func presenter(_ presenter: ItemPresenter, rename item: FileItem, to newName: String) -> Bool {
        commitRename(of: item, to: newName)
    }

    func presenter(_ presenter: ItemPresenter, didChangeSort sort: SortOrder) {
        setSort(sort)
    }

    func presenter(_ presenter: ItemPresenter, dropOperationFor info: NSDraggingInfo, onto folder: FileItem?) -> NSDragOperation {
        guard let destination = folder?.folderURL ?? location.folderURL else { return [] }
        return dropOperation(for: info, into: destination)
    }

    /// What a drop onto `destination` would do. The Trash (the open Trash view or its tree node) moves
    /// items to the Trash properly, so Put Back works; folders inside the Trash and inside an archive
    /// view take no drops.
    func dropOperation(for info: NSDraggingInfo, into destination: URL) -> NSDragOperation {
        guard destination.isFileURL else { return [] }
        if destination.isTrashFolder {
            let urls = DragDrop.fileURLs(from: info)
            guard !urls.isEmpty, urls.allSatisfy({ !$0.isInTrashFolder && !DragDrop.isProtected($0) }) else { return [] }
            return .move
        }
        if Self.isInsideTrash(destination) { return [] }
        return DragDrop.operation(for: info, destination: destination)
    }

    private static func isInsideTrash(_ url: URL) -> Bool {
        var current = url.parentFolder
        while current.lexicalPathKey != "/" {
            if current.isTrashFolder { return true }
            current = current.parentFolder
        }
        return false
    }

    func presenter(_ presenter: ItemPresenter, acceptDrop info: NSDraggingInfo, onto folder: FileItem?) -> Bool {
        guard let destination = folder?.folderURL ?? location.folderURL else { return false }
        return acceptDrop(info, into: destination)
    }

    func acceptDrop(_ info: NSDraggingInfo, into destination: URL) -> Bool {
        let operation = dropOperation(for: info, into: destination)
        let urls = DragDrop.fileURLs(from: info)
        guard operation != [] else { return false }
        if destination.isTrashFolder {
            let removable = urls.filter { !$0.isInTrashFolder && !DragDrop.isProtected($0) }
            guard !removable.isEmpty else { return false }
            DispatchQueue.main.async { [weak self] in
                FileOperationService.shared.trash(removable, window: self?.view.window)
            }
            return true
        }
        if urls.isEmpty {
            // App Store edition: the files can only be written once Arbor may use the folder, and a panel
            // can't run inside the drag. So the drop is refused, Arbor asks, and the next drop works.
            guard !SandboxAccess.isWriteBlocked(destination) else {
                DispatchQueue.main.async { _ = SandboxAccess.ensureAccess(toChange: destination) }
                return false
            }
            // Entries dragged from an archive view here: this window's Cancel stops their extraction too.
            let cancelSource: (() -> Void)? = info.draggingSource != nil ? ArchiveDragBatch.droppedInArbor() : nil
            return receivePromisedFiles(DragDrop.promises(from: info), into: destination, cancelSource: cancelSource)
        }
        // Defer so any conflict prompt doesn't run inside the drag session.
        DispatchQueue.main.async { [weak self] in
            FileOperationService.shared.transfer(urls, to: destination, move: operation == .move, window: self?.view.window) { created in
                self?.selectAfterOperation(created, in: destination)
            }
        }
        return true
    }

    /// Files promised by an archive view or another app are written into a hidden staging folder in
    /// the destination, then moved into place like a paste (conflict prompts, Undo removes them).
    private func receivePromisedFiles(_ promises: [NSFilePromiseReceiver], into destination: URL, cancelSource: (() -> Void)? = nil) -> Bool {
        guard !promises.isEmpty else { return false }
        let staging = destination.appendingPathComponent(ArchiveService.stagingPrefix + UUID().uuidString, isDirectory: true)
        guard (try? FileManager.default.createDirectory(at: staging, withIntermediateDirectories: false)) != nil else { return false }
        StagingRegistry.register(staging)
        // Callbacks arrive on the main queue. There's no time limit (a long video export can take a
        // while); a progress window with Cancel appears instead, and Cancel places what has arrived.
        var received: [URL] = []
        var failures: [Error] = []
        var outstanding = promises.count
        var finished = false
        var progressWindow: ProgressWindowController?
        let finish: () -> Void = { [weak self] in
            guard !finished else { return }
            finished = true
            if outstanding > 0 { cancelSource?() }
            progressWindow?.finish()
            progressWindow = nil  // it holds this closure as its Cancel action
            let window = self?.view.window
            let report = {
                guard let problem = failures.first else { return }
                let missing = promises.count - received.count
                FileOperationService.shared.showAlert(
                    message: String(localized: "\(Format.items(missing)) couldn't be copied here."),
                    info: (problem as NSError).localizedDescription, window: window)
            }
            // After Cancel the source may still be writing into `staging`, so what has arrived is moved
            // to a folder of its own first; `staging` goes once the last answer comes in (or at next launch).
            var placing = received
            var placingFolder = staging
            if outstanding > 0, !received.isEmpty,
               let own = try? ArchiveService.makeStagingFolder(in: destination) {
                placing = received.compactMap { item in
                    let target = own.appendingPathComponent(item.lastPathComponent)
                    return (try? FileManager.default.moveItem(at: item, to: target)) != nil ? target : nil
                }
                placingFolder = own
            }
            guard !placing.isEmpty else {
                if outstanding == 0 || placingFolder != staging { try? FileManager.default.removeItem(at: placingFolder) }
                report()
                return
            }
            FileOperationService.shared.transfer(placing, to: destination, move: true, stagingFolder: placingFolder, window: window) { created in
                self?.selectAfterOperation(created, in: destination)
                report()
            }
        }
        for promise in promises {
            promise.receivePromisedFiles(atDestination: staging, options: [:], operationQueue: .main) { url, error in
                outstanding -= 1
                guard !finished else {
                    // Arrived after Cancel: dropped with the rest of the staging folder.
                    if outstanding == 0 { try? FileManager.default.removeItem(at: staging) }
                    return
                }
                if let error { failures.append(error) } else { received.append(url) }
                if outstanding == 0 { finish() }
            }
        }
        if outstanding > 0 {
            let title = String(localized: "Copying \(Format.items(promises.count)) to “\(destination.lastPathComponent)”")
            let window = ProgressWindowController(title: title, progress: nil, onCancel: finish)
            progressWindow = window
            window.scheduleShow(after: 1, over: view.window)
        }
        return true
    }
}

// MARK: - Navigation pane

extension BrowserViewController: NavigationPaneDelegate {
    func navigationPane(_ pane: NavigationPaneController, didSelect location: Location) {
        navigate(to: location)
    }

    func navigationPane(_ pane: NavigationPaneController, openInNewTab location: Location) {
        AppDelegate.shared.openTab(location, from: view.window)
    }

    func navigationPane(_ pane: NavigationPaneController, menuFor node: TreeNode) -> NSMenu? {
        treeMenu(for: node)
    }

    func navigationPane(_ pane: NavigationPaneController, dropOperationFor info: NSDraggingInfo, into folder: URL) -> NSDragOperation {
        dropOperation(for: info, into: folder)
    }

    func navigationPane(_ pane: NavigationPaneController, acceptDrop info: NSDraggingInfo, into folder: URL) -> Bool {
        acceptDrop(info, into: folder)
    }
}

// MARK: - This Mac

extension BrowserViewController: ThisMacDelegate {
    func thisMac(_ controller: ThisMacViewController, open url: URL) {
        if url.isFileURL { navigate(to: .folder(url)) } else { connect(to: url, remember: false, reconnect: false) }
    }

    func thisMac(_ controller: ThisMacViewController, menuFor url: URL?, isVolume: Bool) -> NSMenu? {
        guard let url else { return nil }
        if !url.isFileURL { return networkLocationMenu(for: url) }
        guard let item = FileItem(url: url) else { return nil }
        return itemMenu(for: [item])
    }

    func thisMacSelectionDidChange(_ controller: ThisMacViewController) {
        selectionDidChange()
    }
}

// MARK: - Address bar

extension BrowserViewController: AddressBarDelegate {
    func addressBarGoBack() { goBack() }
    func addressBarGoForward() { goForward() }
    func addressBarGoUp() { goUp() }
    func addressBarRefresh() { refresh(nil) }

    func addressBarNavigate(to location: Location) {
        navigate(to: location)
    }

    func addressBarSubmit(path: String) -> Bool {
        // Explorer-style shell commands in the address bar: type `cmd`, `terminal`, `zsh`, `bash`, or `powershell`.
        let trimmed = path.trimmingCharacters(in: .whitespaces)
        if ["cmd", "terminal", "zsh", "bash", "powershell"].contains(trimmed.lowercased()),
           location.folderURL != nil {
            openInTerminal(nil)
            presenter?.focusContent()
            return true
        }
        // \\server\share and smb://server/share connect to the server, as in Explorer.
        if trimmed.hasPrefix("\\\\") || trimmed.range(of: "^(smb|cifs|afp|nfs|webdavs?)://", options: [.regularExpression, .caseInsensitive]) != nil,
           let url = NetworkLocations.normalizedURL(trimmed) {
            connect(to: url, remember: false, reconnect: false)
            return true
        }
        switch PathResolver.resolve(path, relativeTo: location.folderURL) {
        case .location(let destination):
            navigate(to: destination)
            presenter?.focusContent()
            return true
        case .file(let url):
            NSWorkspace.shared.open(url)
            return true
        case .web(let url):
            NSWorkspace.shared.open(url)
            return true
        case .notFound(let text):
            FileOperationService.shared.showAlert(
                message: String(localized: "Arbor can't find “\(text)”."),
                info: String(localized: "Check the spelling and try again."),
                window: view.window
            )
            return false
        }
    }

    func addressBarDidFinishEditing() {
        presenter?.focusContent()
    }

    func addressBarSearch(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            if case .search(let root, _) = location {
                if history.canGoBack { goBack() } else { navigate(to: .folder(root)) }
            }
            return
        }
        switch location {
        case .search(let root, _):
            history.replaceCurrent(with: .search(root: root, query: trimmed))
            displayLocation()
        case .folder(let root):
            navigate(to: .search(root: root, query: trimmed))
        case .archive(let url, _):
            navigate(to: .search(root: url.parentFolder, query: trimmed))
        case .thisMac:
            break
        }
    }

    func addressBarHistoryMenu(back: Bool) -> NSMenu? {
        historyMenu(back: back)
    }

    func addressBarSubfolderMenu(for location: Location) -> NSMenu {
        subfolderMenu(for: location)
    }
}

// MARK: - Command bar

extension BrowserViewController: CommandBarDelegate {
    func commandBarNewMenu() -> NSMenu { newMenu() }
    func commandBarSortMenu() -> NSMenu { sortMenu() }
    func commandBarViewMenu() -> NSMenu { viewMenu() }
    func commandBarMoreMenu(including hidden: [CommandBarItem]) -> NSMenu { moreMenu(including: hidden) }
    func commandBarCut() { cut(nil) }
    func commandBarCopy() { copy(nil) }
    func commandBarPaste() { paste(nil) }
    func commandBarRename() { renameSelection(nil) }
    func commandBarShare(from button: NSButton) { share(targetURLs(nil), from: button) }
    func commandBarDelete() { moveToTrash(nil) }
    func commandBarTogglePreview() { togglePreviewPane(nil) }
    func commandBarToggleDetails() { toggleDetailsPane(nil) }
}

// MARK: - Quick Look (Space)

extension BrowserViewController: QLPreviewPanelDataSource, QLPreviewPanelDelegate {
    override func acceptsPreviewPanelControl(_ panel: QLPreviewPanel!) -> Bool { true }

    override func beginPreviewPanelControl(_ panel: QLPreviewPanel!) {
        prepareQuickLookURLs(for: selectedContentItems, panel: panel)
        panel.dataSource = self
        panel.delegate = self
    }

    func prepareQuickLookURLs(for selection: [FileItem], panel: QLPreviewPanel) {
        let regular = selection.filter { !$0.isArchiveEntry }.map(\.url)
        let archiveEntries = selection.filter { $0.isArchiveEntry && !$0.isFolder }
        quickLookURLs = regular
        guard !archiveEntries.isEmpty else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self, weak panel] in
            var extracted: [URL] = []
            for entry in archiveEntries {
                guard let parsed = ArchiveService.parseEntryURL(entry.url) else { continue }
                // An encrypted entry asks for the archive's password once (and remembers it); Cancel
                // there stops asking for the rest of the selection.
                do {
                    extracted.append(try FileOperationService.extractingWithPassword(archive: parsed.archive) {
                        try ArchiveService.extractSingleEntry(archive: parsed.archive, innerPath: parsed.innerPath)
                    })
                } catch let error as CocoaError where error.code == .userCancelled {
                    break
                } catch {
                    continue
                }
            }
            guard !extracted.isEmpty else { return }
            DispatchQueue.main.async {
                guard let self, let panel, panel.isVisible, panel.dataSource === self else { return }
                self.quickLookURLs = regular + extracted
                panel.reloadData()
            }
        }
    }

    override func endPreviewPanelControl(_ panel: QLPreviewPanel!) {
        panel.dataSource = nil
        panel.delegate = nil
    }

    func numberOfPreviewItems(in panel: QLPreviewPanel!) -> Int {
        quickLookURLs.count
    }

    func previewPanel(_ panel: QLPreviewPanel!, previewItemAt index: Int) -> QLPreviewItem! {
        quickLookURLs[index] as NSURL
    }

    /// Arrow keys in the Quick Look panel move the selection in the folder view.
    func previewPanel(_ panel: QLPreviewPanel!, handle event: NSEvent!) -> Bool {
        guard event.type == .keyDown, let presenter else { return false }
        if [KeyCode.up, KeyCode.down, KeyCode.left, KeyCode.right].contains(event.keyCode) {
            presenter.keyView.keyDown(with: event)
            return true
        }
        return false
    }
}
