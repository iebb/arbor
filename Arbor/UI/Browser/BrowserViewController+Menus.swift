import AppKit

/// Context menus and the command bar's drop-down menus.
extension BrowserViewController {
    private func menuItem(_ title: String, _ action: Selector, symbol: String? = nil, key: String = "", modifiers: NSEvent.ModifierFlags = [.command], urls: [URL]? = nil) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.keyEquivalentModifierMask = modifiers
        item.target = self
        if let urls { item.representedObject = urls }
        if let symbol { item.image = NSImage.symbol(symbol) }
        return item
    }

    /// Folder or not, from the loaded listing when the item is in it (menus mustn't stat every item).
    func isKnownFolder(_ url: URL) -> Bool {
        if let item = knownItem(for: url) { return item.isFolder }
        return OpenWithService.isFolder(url)
    }

    // MARK: Menu style

    /// The compact (Windows 11) menu is skipped when ⌥ is held, as Explorer's Shift+right-click does.
    private var wantsCompactMenu: Bool {
        Preferences.shared.contextMenuStyle == .compact && NSApp.currentEvent?.modifierFlags.contains(.option) != true
    }

    /// Keeps Windows 11's short-menu commands from `full` and adds "Show more options".
    private func compactMenu(from full: NSMenu, urls: [URL]?) -> NSMenu {
        let rows = full.items.map {
            ContextMenuModel.Row(action: $0.action.map(NSStringFromSelector), identifier: $0.identifier?.rawValue, isSeparator: $0.isSeparatorItem)
        }
        let keep = ContextMenuModel.compactRows(rows)
        let items = full.items
        full.removeAllItems()
        let menu = NSMenu()
        for index in keep { menu.addItem(items[index]) }
        menu.addItem(.separator())
        let more = NSMenuItem(title: String(localized: "Show more options"), action: #selector(showMoreOptions(_:)), keyEquivalent: functionKey(NSF10FunctionKey))
        more.keyEquivalentModifierMask = [.shift]
        more.target = self
        more.image = NSImage.symbol("ellipsis.circle")
        more.representedObject = urls
        menu.addItem(more)
        return menu
    }

    /// Re-opens the full menu where the short one was, after the short one has closed.
    @objc func showMoreOptions(_ sender: NSMenuItem) {
        let urls = sender.representedObject as? [URL] ?? []
        DispatchQueue.main.async { [weak self] in
            guard let self, let window = self.view.window else { return }
            let items = urls.isEmpty ? [] : self.targetItems(sender)
            let menu = items.isEmpty ? self.fullBackgroundMenu() : self.fullItemMenu(for: items)
            let point = self.view.convert(window.convertPoint(fromScreen: NSEvent.mouseLocation), from: nil)
            menu.popUp(positioning: nil, at: point, in: self.view)
        }
    }

    /// Services and Quick Actions installed apps offer for `urls`: one "Services" submenu, or listed directly.
    private func addServices(for urls: [URL], to menu: NSMenu) {
        let services = MacServices.services(for: urls, isFolder: isKnownFolder)
        guard !services.isEmpty else { return }
        let entries = services.map { service -> NSMenuItem in
            let entry = NSMenuItem(title: service.title, action: #selector(runService(_:)), keyEquivalent: "")
            entry.target = self
            entry.representedObject = (urls, service)
            return entry
        }
        func addIcons() {
            for (entry, service) in zip(entries, services) {
                entry.image = NSWorkspace.shared.icon(forFile: service.providerURL.path).menuSized
            }
        }
        switch ContextMenuModel.servicePlacement(for: Preferences.shared.contextMenuStyle) {
        case .submenu:
            // The app icons are looked up only if the submenu is opened.
            let item = NSMenuItem(title: String(localized: "Services"), action: nil, keyEquivalent: "")
            item.image = NSImage.symbol("gearshape.2")
            let submenu = LazyMenu { _ in addIcons() }
            entries.forEach(submenu.addItem)
            item.submenu = submenu
            menu.addItem(item)
        case .inline:
            addIcons()
            menu.addItem(.separator())
            entries.forEach(menu.addItem)
            menu.addItem(.separator())
        }
    }

    // MARK: Item context menu

    func itemMenu(for items: [FileItem]) -> NSMenu {
        guard !items.isEmpty else { return backgroundMenu() }
        let full = fullItemMenu(for: items)
        // Archive entries and the Trash have short menus already.
        let isSpecial = items.allSatisfy(\.isArchiveEntry) || location.isTrash || items.allSatisfy { $0.url.parentFolder.isTrashFolder }
        return wantsCompactMenu && !isSpecial ? compactMenu(from: full, urls: items.map(\.url)) : full
    }

    func fullItemMenu(for items: [FileItem]) -> NSMenu {
        guard !items.isEmpty else { return fullBackgroundMenu() }
        let urls = items.map(\.url)
        let menu = NSMenu()
        let single = items.count == 1 ? items[0] : nil

        // Virtual entries inside a browsed archive
        if items.allSatisfy(\.isArchiveEntry) {
            let open = menuItem(String(localized: "Open"), #selector(openSelection(_:)), urls: urls)
            open.attributedTitle = NSAttributedString(string: open.title, attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
            menu.addItem(open)
            if items.count == 1 {
                menu.addItem(menuItem(String(localized: "Extract…"), #selector(extractArchiveEntry(_:)), symbol: "archivebox", urls: urls))
            }
            return menu
        }

        // Items inside the Trash / Recycle Bin
        if location.isTrash || urls.allSatisfy(\.isInTrashFolder) {
            let putBack = menuItem(String(localized: "Put Back"), #selector(putBackSelection(_:)), symbol: "arrow.uturn.backward.circle", urls: urls)
            putBack.attributedTitle = NSAttributedString(string: putBack.title, attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
            menu.addItem(putBack)
            menu.addItem(menuItem(String(localized: "Delete Immediately…"), #selector(deletePermanently(_:)), symbol: "trash.slash", urls: urls))
            menu.addItem(.separator())
            menu.addItem(menuItem(String(localized: "Copy"), #selector(copy(_:)), symbol: "doc.on.doc", key: "c", urls: urls))
            menu.addItem(menuItem(String(localized: "Copy as path"), #selector(copyAsPath(_:)), symbol: "link", key: "c", modifiers: [.command, .option], urls: urls))
            menu.addItem(.separator())
            menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", key: "i", urls: urls))
            return menu
        }

        let allFolders = items.allSatisfy(\.isFolder)
        let allImages = items.allSatisfy(\.isImageFile)

        let open = menuItem(String(localized: "Open"), #selector(openSelection(_:)), urls: urls)
        open.attributedTitle = NSAttributedString(string: open.title, attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
        menu.addItem(open)
        if allFolders {
            if Preferences.shared.enableTabs {
                menu.addItem(menuItem(String(localized: "Open in new tab"), #selector(openInNewTab(_:)), symbol: "plus.square.on.square", urls: urls))
            }
            menu.addItem(menuItem(String(localized: "Open in new window"), #selector(openInNewWindow(_:)), symbol: "macwindow.badge.plus", urls: urls))
        }
        menu.addItem(openWithItem(for: urls))
        if let single, single.isSupportedArchive {
            menu.addItem(menuItem(String(localized: "Extract All…"), #selector(extractAll(_:)), symbol: "archivebox", urls: urls))
            menu.addItem(menuItem(String(localized: "Extract Here"), #selector(extractHere(_:)), symbol: "tray.and.arrow.down", urls: urls))
            menu.addItem(menuItem(String(localized: "Extract to…"), #selector(extractToFolder(_:)), symbol: "folder.badge.plus", urls: urls))
        }
        addServices(for: urls, to: menu)
        if allImages {
            menu.addItem(.separator())
            if items.allSatisfy({ ImageRotator.canRotate($0.contentType) }) {
                menu.addItem(menuItem(String(localized: "Rotate right"), #selector(rotateImageRight(_:)), symbol: "rotate.right", urls: urls))
                menu.addItem(menuItem(String(localized: "Rotate left"), #selector(rotateImageLeft(_:)), symbol: "rotate.left", urls: urls))
            }
            if single != nil {
                menu.addItem(menuItem(String(localized: "Set as desktop background"), #selector(setDesktopWallpaper(_:)), symbol: "photo.on.rectangle", urls: urls))
            }
        }
        menu.addItem(.separator())

        menu.addItem(menuItem(String(localized: "Cut"), #selector(cut(_:)), symbol: "scissors", key: "x", urls: urls))
        menu.addItem(menuItem(String(localized: "Copy"), #selector(copy(_:)), symbol: "doc.on.doc", key: "c", urls: urls))
        if let single, single.isFolder {
            menu.addItem(menuItem(String(localized: "Paste"), #selector(paste(_:)), symbol: "doc.on.clipboard", key: "v", urls: urls))
        }
        menu.addItem(menuItem(String(localized: "Copy as path"), #selector(copyAsPath(_:)), symbol: "link", key: "c", modifiers: [.command, .option], urls: urls))
        menu.addItem(.separator())

        let picker = NSSharingServicePicker(items: urls)
        sharePicker = picker
        let share = picker.standardShareMenuItem
        share.identifier = NSUserInterfaceItemIdentifier("share")
        menu.addItem(share)
        menu.addItem(compressMenuItem(for: urls))
        menu.addItem(sendToMenuItem(for: urls))
        if location.folderURL != nil {
            menu.addItem(menuItem(String(localized: "Create alias"), #selector(createAlias(_:)), symbol: "arrowshape.turn.up.right", urls: urls))
        }
        if allFolders {
            menu.addItem(menuItem(String(localized: "Pin to Quick access"), #selector(togglePin(_:)), symbol: "pin", urls: urls))
        }
        menu.addItem(menuItem(String(localized: "Add to Favorites"), #selector(toggleFavorite(_:)), symbol: "star", urls: urls))
        menu.addItem(tagsMenuItem(for: items))
        if let single, single.isFolder {
            menu.addItem(menuItem(String(localized: "Open in Terminal"), #selector(openInTerminal(_:)), symbol: "terminal", urls: urls))
        }
        menu.addItem(menuItem(String(localized: "Show in Finder"), #selector(showInFinder(_:)), symbol: "macwindow", urls: urls))
        if let single, single.url.isVolumeRoot, single.url.pathKey != "/" {
            menu.addItem(menuItem(String(localized: "Eject"), #selector(ejectVolume(_:)), symbol: "eject", urls: urls))
        }
        menu.addItem(.separator())

        if items.count >= 1, location.folderURL != nil || location.isSearch {
            let rename = menuItem(String(localized: "Rename"), #selector(renameSelection(_:)), symbol: "character.cursor.ibeam", key: functionKey(NSF2FunctionKey), modifiers: [])
            menu.addItem(rename)
        }
        menu.addItem(menuItem(String(localized: "Delete"), #selector(moveToTrash(_:)), symbol: "trash", key: "\u{8}", urls: urls))
        menu.addItem(.separator())
        menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", key: "i", urls: urls))
        menu.removeExtraSeparators()
        return menu
    }

    private func tagsMenuItem(for items: [FileItem]) -> NSMenuItem {
        let urls = items.map(\.url)
        let menuItem = NSMenuItem(title: String(localized: "Tags"), action: nil, keyEquivalent: "")
        menuItem.image = NSImage.symbol("tag")
        let submenu = NSMenu()
        let perItemTags = items.map(\.tags)

        func state(for tagName: String) -> NSControl.StateValue {
            let matches = perItemTags.map { list in list.contains { $0.name.caseInsensitiveCompare(tagName) == .orderedSame } }
            if matches.allSatisfy({ $0 }) { return .on }
            if matches.contains(true) { return .mixed }
            return .off
        }

        for color in FinderTagColor.palette {
            let tag = FinderTag(name: color.canonicalName, color: color)
            let entry = NSMenuItem(title: color.localizedName, action: #selector(toggleFinderTag(_:)), keyEquivalent: "")
            entry.target = self
            entry.representedObject = (urls, tag)
            entry.image = FinderTags.dotImage(for: color, diameter: 10)
            entry.state = state(for: color.canonicalName)
            submenu.addItem(entry)
        }

        // Show any custom non-standard tags already assigned to the selected item(s).
        let standardNames = Set(FinderTagColor.palette.map { $0.canonicalName.lowercased() })
        var seenCustom = Set<String>()
        var customTags: [FinderTag] = []
        for list in perItemTags {
            for tag in list where !standardNames.contains(tag.name.lowercased()) {
                if seenCustom.insert(tag.name.lowercased()).inserted {
                    customTags.append(tag)
                }
            }
        }
        if !customTags.isEmpty {
            submenu.addItem(.separator())
            for tag in customTags {
                let entry = NSMenuItem(title: tag.displayName, action: #selector(toggleFinderTag(_:)), keyEquivalent: "")
                entry.target = self
                entry.representedObject = (urls, tag)
                entry.image = FinderTags.dotImage(for: tag.color, diameter: 10)
                entry.state = state(for: tag.name)
                submenu.addItem(entry)
            }
        }

        submenu.addItem(.separator())
        submenu.addItem(self.menuItem(String(localized: "Edit Tags…"), #selector(editFinderTags(_:)), symbol: "pencil", urls: urls))
        if perItemTags.contains(where: { !$0.isEmpty }) {
            submenu.addItem(self.menuItem(String(localized: "Remove All Tags"), #selector(clearFinderTags(_:)), symbol: "tag.slash", urls: urls))
        }
        menuItem.submenu = submenu
        return menuItem
    }

    private func compressMenuItem(for urls: [URL]) -> NSMenuItem {
        let item = NSMenuItem(title: String(localized: "Compress to"), action: nil, keyEquivalent: "")
        item.identifier = NSUserInterfaceItemIdentifier("compressTo")
        item.image = NSImage.symbol("doc.zipper")
        let submenu = NSMenu()
        let advanced = menuItem(String(localized: "Add to archive…"), #selector(addToArchive(_:)), symbol: "slider.horizontal.3", urls: urls)
        advanced.attributedTitle = NSAttributedString(string: advanced.title, attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
        submenu.addItem(advanced)
        submenu.addItem(.separator())
        for format in ArchiveFormat.allCases {
            let entry = NSMenuItem(title: format.title, action: #selector(compressWithFormat(_:)), keyEquivalent: "")
            entry.target = self
            entry.representedObject = (urls, format)
            entry.image = NSImage.symbol("doc.zipper")
            submenu.addItem(entry)
        }
        item.submenu = submenu
        return item
    }

    private func sendToMenuItem(for urls: [URL]) -> NSMenuItem {
        let item = NSMenuItem(title: String(localized: "Send to"), action: nil, keyEquivalent: "")
        item.image = NSImage.symbol("paperplane")
        let submenu = NSMenu()
        submenu.addItem(menuItem(String(localized: "Desktop (create alias)"), #selector(sendToDesktop(_:)), symbol: "menubar.dock.rectangle", urls: urls))
        submenu.addItem(menuItem(String(localized: "Compressed (zipped) folder"), #selector(compressToZip(_:)), symbol: "doc.zipper", urls: urls))
        let external = VolumeService.visibleVolumes().filter { !$0.isRoot && $0.url.pathKey != "/" }
        if !external.isEmpty {
            submenu.addItem(.separator())
            for vol in external {
                let entry = NSMenuItem(title: vol.name, action: #selector(sendToVolume(_:)), keyEquivalent: "")
                entry.target = self
                entry.representedObject = (urls, vol.url)
                entry.image = IconCache.icon(for: vol.url).menuSized
                submenu.addItem(entry)
            }
        }
        item.submenu = submenu
        return item
    }

    /// Open with for files, folders or both: pinned apps, the macOS default, then the apps that tell
    /// macOS they open these items. "Choose another app…" opens the picker.
    private func openWithItem(for urls: [URL]) -> NSMenuItem {
        let item = NSMenuItem(title: String(localized: "Open with"), action: nil, keyEquivalent: "")
        item.identifier = NSUserInterfaceItemIdentifier("openWith")
        item.image = NSImage.symbol("square.grid.3x3.square")
        // Launch Services, app names and icons are asked only when the submenu is opened, not on every
        // right-click. "Choose another app…" is there from the start, so the submenu is never empty.
        let submenu = LazyMenu { [weak self] submenu in self?.addOpenWithApps(to: submenu, for: urls) }
        submenu.addItem(menuItem(String(localized: "Choose another app…"), #selector(showOpenWithPicker(_:)), urls: urls))
        item.submenu = submenu
        return item
    }

    /// Puts the apps above "Choose another app…".
    private func addOpenWithApps(to submenu: NSMenu, for urls: [URL]) {
        var position = 0
        func insert(_ item: NSMenuItem) {
            submenu.insertItem(item, at: position)
            position += 1
        }
        var previous: OpenWithService.Entry.Role?
        for entry in OpenWithService.entries(for: urls, isFolder: isKnownFolder).prefix(16) {
            if previous == nil, entry.role == .pinned {
                insert(.sectionHeader(title: String(localized: "Pinned")))
            } else if previous == .pinned, entry.role != .pinned {
                insert(.separator())
            }
            var title = OpenWithService.displayName(of: entry.appURL)
            if entry.role == .defaultApp { title = String(localized: "\(title) (default)") }
            let app = NSMenuItem(title: title, action: #selector(openWithApplication(_:)), keyEquivalent: "")
            app.target = self
            app.representedObject = [entry.appURL] + urls
            app.image = NSWorkspace.shared.icon(forFile: entry.appURL.path).menuSized
            insert(app)
            previous = entry.role
        }
        if previous != nil { insert(.separator()) }
    }

    // MARK: Background context menu

    func backgroundMenu() -> NSMenu {
        let full = fullBackgroundMenu()
        let isSpecial = location.isTrash || { if case .archive = location { return true }; return false }()
        return wantsCompactMenu && !isSpecial ? compactMenu(from: full, urls: nil) : full
    }

    func fullBackgroundMenu() -> NSMenu {
        let menu = NSMenu()
        let viewItem = NSMenuItem(title: String(localized: "View"), action: nil, keyEquivalent: "")
        viewItem.identifier = NSUserInterfaceItemIdentifier("view")
        viewItem.image = NSImage.symbol("square.grid.2x2")
        viewItem.submenu = viewMenu()
        menu.addItem(viewItem)
        let sortItem = NSMenuItem(title: String(localized: "Sort by"), action: nil, keyEquivalent: "")
        sortItem.identifier = NSUserInterfaceItemIdentifier("sortBy")
        sortItem.image = NSImage.symbol("arrow.up.arrow.down")
        sortItem.submenu = sortMenu()
        menu.addItem(sortItem)
        let groupItem = NSMenuItem(title: String(localized: "Group by"), action: nil, keyEquivalent: "")
        groupItem.image = NSImage.symbol("rectangle.3.group")
        groupItem.submenu = groupByMenu()
        menu.addItem(groupItem)
        menu.addItem(menuItem(String(localized: "Refresh"), #selector(refresh(_:)), symbol: "arrow.clockwise", key: functionKey(NSF5FunctionKey), modifiers: []))
        menu.addItem(.separator())

        if case .archive(let archiveURL, _) = location {
            let urls = [archiveURL]
            menu.addItem(menuItem(String(localized: "Extract All…"), #selector(extractAll(_:)), symbol: "archivebox", urls: urls))
            menu.addItem(menuItem(String(localized: "Extract Here"), #selector(extractHere(_:)), symbol: "tray.and.arrow.down", urls: urls))
            menu.addItem(menuItem(String(localized: "Extract to…"), #selector(extractToFolder(_:)), symbol: "folder.badge.plus", urls: urls))
            menu.addItem(.separator())
            menu.addItem(menuItem(String(localized: "Show in Finder"), #selector(showInFinder(_:)), symbol: "macwindow", urls: urls))
            menu.addItem(.separator())
            menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", key: "i", urls: urls))
            return menu
        }

        if location.isTrash {
            menu.addItem(menuItem(String(localized: "Empty Trash…"), #selector(emptyTrash(_:)), symbol: "trash.slash"))
            menu.addItem(.separator())
            if let folder = location.folderURL {
                menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", key: "i", urls: [folder]))
            }
            return menu
        }

        menu.addItem(menuItem(String(localized: "Paste"), #selector(paste(_:)), symbol: "doc.on.clipboard", key: "v"))
        menu.addItem(menuItem(String(localized: "Paste alias"), #selector(pasteAlias(_:)), symbol: "arrowshape.turn.up.right"))
        let undoManager = FileOperationService.shared.undoManager
        if undoManager.canUndo {
            let undo = NSMenuItem(title: undoManager.undoMenuItemTitle, action: Selector(("undo:")), keyEquivalent: "z")
            undo.image = NSImage.symbol("arrow.uturn.backward")
            menu.addItem(undo)
        }
        menu.addItem(.separator())

        if location.folderURL != nil {
            let newItem = NSMenuItem(title: String(localized: "New"), action: nil, keyEquivalent: "")
            newItem.identifier = NSUserInterfaceItemIdentifier("new")
            newItem.image = NSImage.symbol("plus.circle")
            newItem.submenu = newMenu()
            menu.addItem(newItem)
            menu.addItem(.separator())
        }

        if let folder = location.folderURL {
            menu.addItem(openWithItem(for: [folder]))
            menu.addItem(menuItem(String(localized: "Open in Terminal"), #selector(openInTerminal(_:)), symbol: "terminal"))
            menu.addItem(menuItem(String(localized: "Show in Finder"), #selector(showInFinder(_:)), symbol: "macwindow", urls: [folder]))
            addServices(for: [folder], to: menu)
            menu.addItem(.separator())
            menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", key: "i", urls: [folder]))
        }
        menu.removeExtraSeparators()
        return menu
    }

    // MARK: Drop-down menus (also used by the command bar)

    func newMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(menuItem(String(localized: "Folder"), #selector(newFolder(_:)), symbol: "folder.badge.plus", key: "n", modifiers: [.command, .shift]))
        menu.addItem(.separator())
        let templates = NewItemTemplates.availableTemplates()
        var addedUserSeparator = false
        for template in templates {
            if case .userFile = template.source, !addedUserSeparator {
                menu.addItem(.separator())
                addedUserSeparator = true
            }
            let key = template.id == "txt" ? "n" : ""
            let item = NSMenuItem(title: template.title, action: #selector(newFromTemplate(_:)), keyEquivalent: key)
            item.keyEquivalentModifierMask = template.id == "txt" ? [.command, .option] : []
            item.target = self
            item.representedObject = template
            item.image = NewItemTemplates.icon(for: template)
            menu.addItem(item)
        }
        menu.addItem(.separator())
        menu.addItem(menuItem(String(localized: "Open Templates Folder…"), #selector(openTemplatesFolder(_:)), symbol: "folder.badge.gearshape"))
        return menu
    }

    func viewMenu() -> NSMenu {
        let menu = NSMenu()
        for (index, mode) in ViewMode.allCases.enumerated() {
            let item = menuItem(mode.title, #selector(setViewModeFromMenu(_:)), symbol: mode.symbolName, key: "\(mode.shortcutNumber)", modifiers: [.control, .shift])
            item.tag = index
            item.state = mode == viewSettings.viewMode ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())
        let show = NSMenuItem(title: String(localized: "Show"), action: nil, keyEquivalent: "")
        let showMenu = NSMenu()
        let compact = menuItem(String(localized: "Compact view"), #selector(toggleOption(_:)))
        compact.representedObject = FolderOption.compactView.rawValue
        showMenu.addItem(compact)
        let inWindowMenuBar = menuItem(String(localized: "Menu Bar"), #selector(toggleOption(_:)))
        inWindowMenuBar.representedObject = FolderOption.showMenuBar.rawValue
        showMenu.addItem(inWindowMenuBar)
        showMenu.addItem(menuItem(String(localized: "Navigation pane"), #selector(toggleNavigationPane(_:))))
        showMenu.addItem(menuItem(String(localized: "Preview pane"), #selector(togglePreviewPane(_:)), key: "p", modifiers: [.option]))
        showMenu.addItem(menuItem(String(localized: "Details pane"), #selector(toggleDetailsPane(_:)), key: "p", modifiers: [.option, .shift]))
        let dualPane = NSMenuItem(title: String(localized: "Dual Pane"), action: #selector(AppDelegate.toggleDualPane(_:)), keyEquivalent: "2")
        dualPane.keyEquivalentModifierMask = [.command, .option]
        showMenu.addItem(dualPane)
        showMenu.addItem(.separator())
        let checkBoxes = menuItem(String(localized: "Item check boxes"), #selector(toggleOption(_:)))
        checkBoxes.representedObject = FolderOption.itemCheckBoxes.rawValue
        showMenu.addItem(checkBoxes)
        showMenu.addItem(menuItem(String(localized: "File name extensions"), #selector(toggleFileExtensions(_:))))
        showMenu.addItem(menuItem(String(localized: "Hidden items"), #selector(toggleHiddenItems(_:)), key: ".", modifiers: [.command, .shift]))
        show.image = NSImage.symbol("eye")
        show.submenu = showMenu
        menu.addItem(show)
        return menu
    }

    func sortMenu() -> NSMenu {
        let menu = NSMenu()
        for (index, key) in SortKey.allCases.enumerated() {
            let item = menuItem(key.title, #selector(sortByFromMenu(_:)))
            item.tag = index
            item.state = key == viewSettings.sort.key ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())
        let ascending = menuItem(String(localized: "Ascending"), #selector(setSortAscending(_:)))
        ascending.state = viewSettings.sort.ascending ? .on : .off
        menu.addItem(ascending)
        let descending = menuItem(String(localized: "Descending"), #selector(setSortDescending(_:)))
        descending.state = viewSettings.sort.ascending ? .off : .on
        menu.addItem(descending)
        menu.addItem(.separator())
        let group = NSMenuItem(title: String(localized: "Group by"), action: nil, keyEquivalent: "")
        group.image = NSImage.symbol("rectangle.3.group")
        group.submenu = groupByMenu()
        menu.addItem(group)
        return menu
    }

    func groupByMenu() -> NSMenu {
        let menu = NSMenu()
        for (index, key) in GroupKey.allCases.enumerated() {
            let item = menuItem(key.title, #selector(groupByFromMenu(_:)))
            item.tag = index
            item.state = key == viewSettings.groupBy ? .on : .off
            menu.addItem(item)
            if key == .none { menu.addItem(.separator()) }
        }
        return menu
    }

    /// The command bar's ⋯ menu. `hidden` are the commands whose buttons don't fit at the moment.
    func moreMenu(including hidden: [CommandBarItem] = []) -> NSMenu {
        let menu = NSMenu()
        for group in [CommandBarItem.editing, CommandBarItem.layout, CommandBarItem.panes] {
            let items = group.filter(hidden.contains)
            guard !items.isEmpty else { continue }
            items.map(commandBarMenuItem).forEach(menu.addItem)
            menu.addItem(.separator())
        }
        menu.addItem(menuItem(String(localized: "Undo"), Selector(("undo:")), symbol: "arrow.uturn.backward", key: "z"))
        menu.items.last?.target = nil
        menu.addItem(.separator())
        let selectAll = NSMenuItem(title: String(localized: "Select all"), action: #selector(NSResponder.selectAll(_:)), keyEquivalent: "a")
        selectAll.image = NSImage.symbol("checkmark.circle")
        menu.addItem(selectAll)
        menu.addItem(menuItem(String(localized: "Select none"), #selector(selectNone(_:)), symbol: "circle"))
        menu.addItem(menuItem(String(localized: "Invert selection"), #selector(invertSelection(_:)), symbol: "circle.lefthalf.filled"))
        menu.addItem(.separator())
        let selectionURLs = targetURLs(nil)
        if !selectionURLs.isEmpty {
            menu.addItem(compressMenuItem(for: selectionURLs))
        } else {
            menu.addItem(menuItem(String(localized: "Compress to ZIP file"), #selector(compressToZip(_:)), symbol: "doc.zipper"))
        }
        menu.addItem(menuItem(String(localized: "Extract All…"), #selector(extractAll(_:)), symbol: "archivebox"))
        menu.addItem(menuItem(String(localized: "Copy as path"), #selector(copyAsPath(_:)), symbol: "link", key: "c", modifiers: [.command, .option]))
        menu.addItem(menuItem(String(localized: "Open in Terminal"), #selector(openInTerminal(_:)), symbol: "terminal"))
        menu.addItem(.separator())
        menu.addItem(menuItem(String(localized: "Map network drive…"), #selector(mapNetworkDrive(_:)), symbol: "externaldrive.badge.plus"))
        menu.addItem(menuItem(String(localized: "Connect to Server…"), #selector(connectToServer(_:)), symbol: "network", key: "k"))
        menu.addItem(.separator())
        menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", key: "i"))
        let options = NSMenuItem(title: String(localized: "Options"), action: #selector(AppDelegate.showSettings(_:)), keyEquivalent: ",")
        options.image = NSImage.symbol("gearshape")
        menu.addItem(options)
        return menu
    }

    /// A command bar button as a menu item, for when the button doesn't fit.
    private func commandBarMenuItem(_ item: CommandBarItem) -> NSMenuItem {
        func withSubmenu(_ title: String, _ symbol: String, _ submenu: NSMenu) -> NSMenuItem {
            let entry = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            entry.image = NSImage.symbol(symbol)
            entry.submenu = submenu
            return entry
        }
        switch item {
        case .new: return withSubmenu(String(localized: "New"), "plus.circle", newMenu())
        case .cut: return menuItem(String(localized: "Cut"), #selector(cut(_:)), symbol: "scissors", key: "x")
        case .copy: return menuItem(String(localized: "Copy"), #selector(copy(_:)), symbol: "doc.on.doc", key: "c")
        case .paste: return menuItem(String(localized: "Paste"), #selector(paste(_:)), symbol: "doc.on.clipboard", key: "v")
        case .rename: return menuItem(String(localized: "Rename"), #selector(renameSelection(_:)), symbol: "character.cursor.ibeam", key: functionKey(NSF2FunctionKey), modifiers: [])
        case .share:
            let urls = targetURLs(nil)
            guard !urls.isEmpty else {
                let share = NSMenuItem(title: String(localized: "Share"), action: nil, keyEquivalent: "")
                share.image = NSImage.symbol("square.and.arrow.up")
                share.isEnabled = false
                return share
            }
            let picker = NSSharingServicePicker(items: urls)
            sharePicker = picker
            return picker.standardShareMenuItem
        case .delete: return menuItem(String(localized: "Delete"), #selector(moveToTrash(_:)), symbol: "trash", key: "\u{8}")
        case .sort: return withSubmenu(String(localized: "Sort"), "arrow.up.arrow.down", sortMenu())
        case .view: return withSubmenu(String(localized: "View"), "square.grid.2x2", viewMenu())
        case .preview:
            let entry = menuItem(String(localized: "Preview"), #selector(togglePreviewPane(_:)), symbol: "sidebar.right")
            entry.state = !previewSplitItem.isCollapsed && sidePaneMode == .preview ? .on : .off
            return entry
        case .details:
            let entry = menuItem(String(localized: "Details"), #selector(toggleDetailsPane(_:)), symbol: "info.circle")
            entry.state = !previewSplitItem.isCollapsed && sidePaneMode == .details ? .on : .off
            return entry
        }
    }

    // MARK: Tree, This Mac and history menus

    func treeMenu(for node: TreeNode) -> NSMenu? {
        guard node.kind != .separator else { return nil }
        let menu = NSMenu()
        if node.kind == .thisMac {
            if Preferences.shared.enableTabs {
                menu.addItem(menuItem(String(localized: "Open in new tab"), #selector(openThisMacInNewTab(_:))))
                menu.addItem(.separator())
            }
            menu.addItem(menuItem(String(localized: "Map network drive…"), #selector(mapNetworkDrive(_:)), symbol: "externaldrive.badge.plus"))
            return menu
        }
        if node.kind == .trash, let url = node.url {
            let urls = [url]
            if Preferences.shared.enableTabs {
                menu.addItem(menuItem(String(localized: "Open in new tab"), #selector(openInNewTab(_:)), symbol: "plus.square.on.square", urls: urls))
            }
            menu.addItem(menuItem(String(localized: "Open in new window"), #selector(openInNewWindow(_:)), symbol: "macwindow.badge.plus", urls: urls))
            menu.addItem(.separator())
            menu.addItem(menuItem(String(localized: "Empty Trash…"), #selector(emptyTrash(_:)), symbol: "trash.slash"))
            menu.addItem(.separator())
            menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", urls: urls))
            return menu
        }
        guard let url = node.url else { return nil }
        let urls = [url]
        if Preferences.shared.enableTabs {
            menu.addItem(menuItem(String(localized: "Open in new tab"), #selector(openInNewTab(_:)), symbol: "plus.square.on.square", urls: urls))
        }
        menu.addItem(menuItem(String(localized: "Open in new window"), #selector(openInNewWindow(_:)), symbol: "macwindow.badge.plus", urls: urls))
        menu.addItem(.separator())
        if node.kind != .volume {
            menu.addItem(menuItem(String(localized: "Cut"), #selector(cut(_:)), symbol: "scissors", urls: urls))
        }
        menu.addItem(menuItem(String(localized: "Copy"), #selector(copy(_:)), symbol: "doc.on.doc", urls: urls))
        menu.addItem(menuItem(String(localized: "Paste"), #selector(paste(_:)), symbol: "doc.on.clipboard", urls: urls))
        menu.addItem(menuItem(String(localized: "Copy as path"), #selector(copyAsPath(_:)), symbol: "link", urls: urls))
        menu.addItem(.separator())
        if node.kind != .volume {
            menu.addItem(menuItem(Preferences.shared.isPinned(url) ? String(localized: "Unpin from Quick access") : String(localized: "Pin to Quick access"), #selector(togglePin(_:)), symbol: "pin", urls: urls))
        }
        menu.addItem(menuItem(String(localized: "Open in Terminal"), #selector(openInTerminal(_:)), symbol: "terminal", urls: urls))
        menu.addItem(menuItem(String(localized: "Show in Finder"), #selector(showInFinder(_:)), symbol: "macwindow", urls: urls))
        if node.kind == .volume, url.pathKey != "/" {
            menu.addItem(menuItem(String(localized: "Eject"), #selector(ejectVolume(_:)), symbol: "eject", urls: urls))
        }
        menu.addItem(.separator())
        menu.addItem(menuItem(String(localized: "Properties"), #selector(showProperties(_:)), symbol: "info.circle", urls: urls))
        return menu
    }

    /// Right-click on a mapped server that isn't connected.
    func networkLocationMenu(for url: URL) -> NSMenu {
        let menu = NSMenu()
        let connect = NSMenuItem(title: String(localized: "Connect"), action: #selector(connectNetworkLocation(_:)), keyEquivalent: "")
        connect.target = self
        connect.representedObject = url
        connect.attributedTitle = NSAttributedString(string: connect.title, attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
        menu.addItem(connect)
        menu.addItem(.separator())
        let forget = NSMenuItem(title: String(localized: "Remove from This Mac"), action: #selector(forgetNetworkLocation(_:)), keyEquivalent: "")
        forget.target = self
        forget.representedObject = url
        forget.image = NSImage.symbol("minus.circle")
        menu.addItem(forget)
        return menu
    }

    @objc func openThisMacInNewTab(_ sender: Any?) {
        AppDelegate.shared.openTab(.thisMac, from: view.window)
    }

    func historyMenu(back: Bool) -> NSMenu? {
        let entries = back ? Array(history.backStack.reversed()) : Array(history.forwardStack.reversed())
        guard !entries.isEmpty else { return nil }
        let menu = NSMenu()
        for (index, location) in entries.prefix(15).enumerated() {
            let item = NSMenuItem(title: location.title, action: back ? #selector(goBackInHistory(_:)) : #selector(goForwardInHistory(_:)), keyEquivalent: "")
            item.target = self
            item.tag = index + 1
            item.image = Breadcrumbs.icon(for: location)?.menuSized
            menu.addItem(item)
        }
        return menu
    }

    /// The › menu next to each breadcrumb: that folder's subfolders (or the drives, for This Mac).
    func subfolderMenu(for location: Location) -> NSMenu {
        let menu = NSMenu()
        var entries: [(String, URL)] = []
        var isUnreadable = false
        switch location {
        case .thisMac:
            entries = VolumeService.visibleVolumes().map { ($0.name, $0.url) }
        case .folder(let url):
            // Only folders are looked at in detail; files are skipped after one cheap check.
            entries = DirectoryLoader.subfoldersNow(of: url, showHidden: Preferences.shared.showHidden,
                                                    hideProtected: Preferences.shared[.hideProtectedSystemFiles])
                .map { ($0.name, $0.folderURL ?? $0.url) }
            isUnreadable = entries.isEmpty && DirectoryLoader.isUnreadable(url)
        case .search, .archive:
            break
        }
        if entries.isEmpty {
            let empty = NSMenuItem(title: isUnreadable ? String(localized: "Arbor isn't allowed to read this folder") : String(localized: "No folders"), action: nil, keyEquivalent: "")
            empty.isEnabled = false
            menu.addItem(empty)
        }
        for (title, url) in entries.prefix(200) {
            let item = NSMenuItem(title: title, action: #selector(goToFolder(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = url
            // The exact icon when it's already known; otherwise the generic folder icon, without a disk read.
            item.image = (IconCache.cachedIcon(for: url) ?? NSWorkspace.shared.icon(for: .folder)).menuSized
            if let current = self.location.scopeURL, current.isSameItem(as: url) || current.isDescendant(of: url) {
                item.attributedTitle = NSAttributedString(string: title, attributes: [.font: NSFont.boldSystemFont(ofSize: NSFont.systemFontSize)])
            }
            menu.addItem(item)
        }
        return menu
    }
}

/// A submenu whose items are made the first time it's about to open.
final class LazyMenu: NSMenu, NSMenuDelegate {
    private var fill: ((NSMenu) -> Void)?

    init(fill: @escaping (NSMenu) -> Void) {
        self.fill = fill
        super.init(title: "")
        delegate = self
    }

    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func menuNeedsUpdate(_ menu: NSMenu) {
        guard let fill else { return }
        self.fill = nil
        fill(self)
    }
}

private extension NSMenu {
    /// Drops leading, trailing and back-to-back separators left by optional sections.
    func removeExtraSeparators() {
        var previousWasSeparator = true
        for item in items {
            if item.isSeparatorItem, previousWasSeparator { removeItem(item) } else { previousWasSeparator = item.isSeparatorItem }
        }
        if let last = items.last, last.isSeparatorItem { removeItem(last) }
    }
}
