import AppKit
import Quartz

/// One Explorer tab: address bar, command bar, navigation pane, folder view, preview pane, status bar.
///
/// It owns the tab's state (location, history, items, view settings) and is the single place
/// where commands from menus, the command bar, context menus and the keyboard are carried out.
final class BrowserViewController: NSViewController {
    // MARK: State
    var history: NavigationHistory
    var location: Location { history.current }
    private(set) var rawItems: [FileItem] = []
    private(set) var items: [FileItem] = []
    /// `items` keyed by `itemKey`, for looking an item up without touching the disk.
    private(set) var itemsByPath: [String: FileItem] = [:]
    /// A folder read is running; refreshes asked for meanwhile are folded into one more read after it.
    private var folderLoadInFlight = false
    private var refreshQueued = false
    /// The preferences that change *which* items are listed (see `preferencesChanged`).
    private var listingSignature = BrowserViewController.currentListingSignature
    var viewSettings: FolderViewSettings
    private var loadGeneration = 0
    /// Reads the Finder tags of a listed folder after it's shown.
    private var tagTask: Task<Void, Never>?
    /// The Trash folders the Trash view last listed (every drive's), to notice a drive coming or going.
    private var listedTrashFolders: [URL] = []
    private var loadTask: Task<Void, Never>?
    private var searchTask: Task<Void, Never>?
    private(set) var isBusy = false { didSet { statusBar.setBusy(isBusy) } }
    private var pendingSelection: Set<URL> = []
    private var pendingSelectionDeadline = Date.distantPast
    var pendingRename: URL?
    var renameBatch: [FileItem] = []
    var lastTypeSelect = Date.distantPast
    /// Search results not yet shown, and the timer that shows them.
    private var searchPending: [FileItem] = []
    private var searchFlush: DispatchWorkItem?
    /// ⌘-scroll deltas added up until they make one layout step.
    var zoomScrollAccumulator: CGFloat = 0
    var quickLookURLs: [URL] = []
    var sharePicker: NSSharingServicePicker?

    enum SidePaneMode { case none, preview, details }

    // MARK: Views
    let menuBar = InWindowMenuBarView()
    let addressBar = AddressBarView()
    let commandBar = CommandBarView()
    let statusBar = StatusBarView()
    let navigationPane = NavigationPaneController()
    let contentHost = ContentHostViewController()
    let sidePaneHost = ContentHostViewController()
    let previewPane = PreviewPaneController()
    let detailsPane = DetailsPaneController()
    private(set) var sidePaneMode: SidePaneMode = .none
    private let splitController = NSSplitViewController()
    private(set) var navigationSplitItem: NSSplitViewItem!
    private(set) var previewSplitItem: NSSplitViewItem!
    lazy var detailsController: DetailsViewController = {
        let controller = DetailsViewController()
        controller.delegate = self
        return controller
    }()
    lazy var iconsController: IconGridViewController = {
        let controller = IconGridViewController()
        controller.delegate = self
        return controller
    }()
    lazy var thisMacController: ThisMacViewController = {
        let controller = ThisMacViewController()
        controller.delegate = self
        return controller
    }()
    private(set) var presenter: ItemPresenter?
    private let watcher = DirectoryWatcher()
    private let menuBarSeparator = NSBox()
    private var menuBarHeight: NSLayoutConstraint!
    private let statusSeparator = NSBox()
    private var statusBarHeight: NSLayoutConstraint!
    private var observers: [NSObjectProtocol] = []
    private var didApplyInitialSplit = false

    /// The right half of Dual Pane. It starts without a navigation pane, and its pane layout is its own:
    /// it's never saved as the layout for new windows.
    let isSecondary: Bool

    init(location: Location, select: [URL] = [], isSecondary: Bool = false) {
        self.isSecondary = isSecondary
        let start = location.normalized
        history = NavigationHistory(start: start)
        viewSettings = FolderViewStore.shared.settings(for: start)
        super.init(nibName: nil, bundle: nil)
        setPendingSelection(Set(select))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
        loadTask?.cancel()
        searchTask?.cancel()
    }

    // MARK: Layout

    override func loadView() {
        let root = WindowBackgroundView(frame: NSRect(x: 0, y: 0, width: 1180, height: 720))

        addChild(splitController)
        let split = splitController.splitView
        split.isVertical = true
        split.dividerStyle = .thin
        if !isSecondary { split.autosaveName = "ArborMainSplit" }

        navigationSplitItem = NSSplitViewItem(viewController: navigationPane)
        navigationSplitItem.minimumThickness = 150
        navigationSplitItem.maximumThickness = 520
        navigationSplitItem.canCollapse = true
        navigationSplitItem.holdingPriority = NSLayoutConstraint.Priority(260)
        navigationSplitItem.isCollapsed = isSecondary || !Preferences.shared.showNavigationPane

        let contentItem = NSSplitViewItem(viewController: contentHost)
        contentItem.minimumThickness = 320

        previewSplitItem = NSSplitViewItem(viewController: sidePaneHost)
        previewSplitItem.minimumThickness = 220
        previewSplitItem.canCollapse = true
        previewSplitItem.holdingPriority = NSLayoutConstraint.Priority(259)
        if Preferences.shared.showPreviewPane {
            sidePaneMode = .preview
            sidePaneHost.show(previewPane)
            previewSplitItem.isCollapsed = false
        } else if Preferences.shared.showDetailsPane {
            sidePaneMode = .details
            sidePaneHost.show(detailsPane)
            previewSplitItem.isCollapsed = false
        } else {
            sidePaneMode = .none
            previewSplitItem.isCollapsed = true
        }
        detailsPane.onOpenProperties = { [weak self] in self?.showProperties(nil) }

        splitController.splitViewItems = [navigationSplitItem, contentItem, previewSplitItem]

        let separator = NSBox()
        separator.boxType = .separator
        menuBarSeparator.boxType = .separator
        let topSeparator = statusSeparator
        topSeparator.boxType = .separator
        let splitView = splitController.view
        for subview in [menuBar, menuBarSeparator, addressBar, commandBar, separator, splitView, topSeparator, statusBar] {
            subview.translatesAutoresizingMaskIntoConstraints = false
            root.addSubview(subview)
        }
        menuBarHeight = menuBar.heightAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            menuBar.topAnchor.constraint(equalTo: root.topAnchor),
            menuBar.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            menuBar.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            menuBarHeight,

            menuBarSeparator.topAnchor.constraint(equalTo: menuBar.bottomAnchor),
            menuBarSeparator.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            menuBarSeparator.trailingAnchor.constraint(equalTo: root.trailingAnchor),

            addressBar.topAnchor.constraint(equalTo: menuBarSeparator.bottomAnchor),
            addressBar.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            addressBar.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            addressBar.heightAnchor.constraint(equalToConstant: 42),

            commandBar.topAnchor.constraint(equalTo: addressBar.bottomAnchor),
            commandBar.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            commandBar.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            commandBar.heightAnchor.constraint(equalToConstant: 38),

            separator.topAnchor.constraint(equalTo: commandBar.bottomAnchor),
            separator.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: root.trailingAnchor),

            splitView.topAnchor.constraint(equalTo: separator.bottomAnchor),
            splitView.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            splitView.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            splitView.bottomAnchor.constraint(equalTo: topSeparator.topAnchor),

            topSeparator.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            topSeparator.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            topSeparator.bottomAnchor.constraint(equalTo: statusBar.topAnchor),

            statusBar.leadingAnchor.constraint(equalTo: root.leadingAnchor),
            statusBar.trailingAnchor.constraint(equalTo: root.trailingAnchor),
            statusBar.bottomAnchor.constraint(equalTo: root.bottomAnchor),
        ])
        statusBarHeight = statusBar.heightAnchor.constraint(equalToConstant: 26)
        statusBarHeight.isActive = true
        view = root
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addressBar.delegate = self
        commandBar.delegate = self
        navigationPane.delegate = self
        statusBar.onViewModeSelected = { [weak self] mode in self?.setViewMode(mode) }
        applyMenuBarVisibility()
        applyStatusBarVisibility()
        watcher.onChange = { [weak self] in self?.refreshContents() }

        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: .arborPreferencesChanged, object: nil, queue: .main) { [weak self] _ in
            self?.preferencesChanged()
        })
        // Access was just allowed: read again a page that is showing a message instead of files.
        observers.append(center.addObserver(forName: .arborAccessChanged, object: nil, queue: .main) { [weak self] _ in
            guard let self, self.location.isThisMac || self.contentHost.message != nil else { return }
            self.reload()
        })
        observers.append(center.addObserver(forName: .arborFoldersChanged, object: nil, queue: .main) { [weak self] note in
            guard let self else { return }
            let folders = note.userInfo?["folders"] as? [URL] ?? []
            if self.location.isSearch {
                self.updateSearchResults(in: folders)
            } else if let current = self.location.folderURL,
                      folders.contains(where: { $0.isSameItem(as: current) || (self.location.isTrash && $0.isTrashFolder) }) {
                self.refreshContents()
            }
        })
        observers.append(center.addObserver(forName: .arborClipboardChanged, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.presenter?.updateDecorations(self.presentationContext())
            self.updateCommandStates()
        })
        observers.append(center.addObserver(forName: .arborVolumesChanged, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            if self.location.isThisMac { self.thisMacController.reload() }
            // Answered from the cached drive list: asking the disk could hang on a share that just dropped.
            if let folder = self.location.scopeURL, !VolumeService.isOnMountedVolume(folder) {
                self.history.replaceCurrent(with: .thisMac)
                self.displayLocation()
            }
        })
        observers.append(center.addObserver(forName: .arborTrashChanged, object: nil, queue: .main) { [weak self] _ in
            // The background check found another drive's Trash (or lost one): list the Trash view again.
            guard let self, self.location.isTrash,
                  Set(TrashService.shared.knownTrashFolders.map(\.lexicalPathKey)) != Set(self.listedTrashFolders.map(\.lexicalPathKey))
            else { return }
            self.refreshContents()
        })
        observers.append(center.addObserver(forName: .arborRecentsChanged, object: nil, queue: .main) { [weak self] _ in
            guard let self, self.location.isThisMac else { return }
            self.thisMacController.reload()
        })

        displayLocation()
    }

    override func viewWillAppear() {
        super.viewWillAppear()
        updateWindowTitle()
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        guard !didApplyInitialSplit else { return }
        didApplyInitialSplit = true
        if UserDefaults.standard.object(forKey: "NSSplitView Subview Frames ArborMainSplit") == nil {
            splitController.splitView.setPosition(230, ofDividerAt: 0)
        }
        presenter?.focusContent()
    }

    // MARK: Navigation

    /// Go somewhere new (adds to Back history). Opening a file path opens the file instead.
    func navigate(to target: Location, select: Set<URL> = []) {
        let destination = target.normalized
        if case .folder(let url) = destination {
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) else {
                FileOperationService.shared.showAlert(
                    message: String(localized: "Arbor can't find “\(url.path)”."),
                    info: String(localized: "Check the spelling and try again."),
                    window: view.window
                )
                return
            }
            if !isDirectory.boolValue {
                NSWorkspace.shared.open(url)
                return
            }
        }
        guard destination != location else {
            if !select.isEmpty { presenter?.select(select, scroll: true) } else { reload() }
            return
        }
        history.visit(destination)
        setPendingSelection(select)
        displayLocation()
    }

    func goBack(steps: Int = 1) {
        let from = location
        guard history.goBack(steps: steps) != nil else { return }
        setPendingSelection(childSelection(from: from, to: location))
        displayLocation()
    }

    func goForward(steps: Int = 1) {
        let from = location
        guard history.goForward(steps: steps) != nil else { return }
        setPendingSelection(childSelection(from: from, to: location))
        displayLocation()
    }

    func goUp() {
        guard let parent = parentLocation(of: location) else { return }
        let from = location
        navigate(to: parent, select: childSelection(from: from, to: parent))
    }

    func parentLocation(of location: Location) -> Location? {
        switch location {
        case .thisMac: return nil
        case .search(let root, _): return .folder(root)
        case .folder(let url): return url.isVolumeRoot ? .thisMac : .folder(url.parentFolder)
        case .archive(let url, let innerPath):
            let normalized = ArchiveService.normalizeInnerPath(innerPath)
            if normalized.isEmpty { return .folder(url.parentFolder) }
            let parts = normalized.split(separator: "/").dropLast()
            return .archive(url: url, innerPath: parts.joined(separator: "/"))
        }
    }

    /// Going up or back selects the folder you came from, like Explorer.
    private func childSelection(from: Location, to: Location) -> Set<URL> {
        guard let fromURL = from.scopeURL else { return [] }
        guard let toURL = to.folderURL else {
            return to.isThisMac ? Set(VolumeService.volume(containing: fromURL, in: VolumeService.mountedVolumes()).map { [$0.url] } ?? []) : []
        }
        guard fromURL.isDescendant(of: toURL), let first = fromURL.folderChain(below: toURL).first else { return [] }
        return [first]
    }

    func setPendingSelection(_ urls: Set<URL>) {
        pendingSelection = urls
        pendingSelectionDeadline = Date().addingTimeInterval(3)
    }

    /// Shows the current location: picks the view, starts loading or searching, updates the chrome.
    func displayLocation() {
        loadTask?.cancel()
        searchTask?.cancel()
        folderLoadInFlight = false
        refreshQueued = false
        loadGeneration += 1
        isBusy = false
        rawItems = []
        items = []
        viewSettings = FolderViewStore.shared.settings(for: location)
        updateChrome()
        navigationPane.reveal(location)

        switch location {
        case .thisMac:
            watcher.watch(nil)
            presenter = nil
            contentHost.show(thisMacController)
            contentHost.setMessage(nil)
            thisMacController.reload()
            if let selected = pendingSelection.first { thisMacController.select(selected) }
            pendingSelection = []
        case .folder(let url):
            // Start watching only after DirectoryLoader.load succeeds so TCC-protected folders
            // (Desktop, Documents, Downloads) prompt cleanly on the background load thread.
            watcher.watch(nil)
            if Preferences.shared[.showFrequentFolders] { RecentItems.shared.recordFolderVisit(url) }
            installPresenter()
            presenter?.show(items: [], context: presentationContext(), scrollToTop: true)
            reload(scrollToTop: true)
        case .search(let root, let query):
            watcher.watch(nil)
            installPresenter()
            startSearch(root: root, query: query)
        case .archive:
            watcher.watch(nil)
            installPresenter()
            presenter?.show(items: [], context: presentationContext(), scrollToTop: true)
            reload(scrollToTop: true)
        }
        selectionDidChange()
    }

    func updateChrome() {
        addressBar.display(
            location: location,
            canGoBack: history.canGoBack,
            canGoForward: history.canGoForward,
            canGoUp: parentLocation(of: location) != nil
        )
        statusBar.viewMode = viewSettings.viewMode
        updateWindowTitle()
    }

    private func updateWindowTitle() {
        // "Display the full path in the title bar" (the tab keeps the short name, as in Explorer).
        var title = location.title
        if Preferences.shared[.fullPathInTitleBar], case .folder(let url) = location { title = url.pathKey }
        view.window?.title = title
        view.window?.tab.title = location.title
    }

    /// "Always show menus": optional in-window menu bar directly under the title bar (off by default).
    private func applyMenuBarVisibility() {
        let visible = Preferences.shared[.showMenuBar]
        menuBar.isHidden = !visible
        menuBarSeparator.isHidden = !visible
        menuBarHeight.constant = visible ? 28 : 0
    }

    /// "Show status bar".
    private func applyStatusBarVisibility() {
        let visible = Preferences.shared[.showStatusBar]
        statusBar.isHidden = !visible
        statusSeparator.isHidden = !visible
        statusBarHeight.constant = visible ? 26 : 0
    }

    /// Swaps between the Details table and the icon grid as the view mode requires.
    func installPresenter() {
        let mode = viewSettings.viewMode
        let target: ItemPresenter = mode == .details ? detailsController : iconsController
        if mode != .details { iconsController.setMode(mode) }
        let previous = presenter
        let window = view.window
        let hadFocus = previous?.containsFirstResponder == true || window?.firstResponder == nil || window?.firstResponder === window
        presenter = target
        contentHost.show(target)
        if previous !== target {
            let selection = Set(previous?.selectedItems.map(\.url) ?? [])
            target.show(items: items, context: presentationContext(), scrollToTop: true)
            if !selection.isEmpty { target.select(selection, scroll: true) }
            // The old view just left the window; hand keyboard focus to the new one.
            if hadFocus || window?.firstResponder == nil || window?.firstResponder === window { target.focusContent() }
        }
    }

    func presentationContext() -> PresentationContext {
        PresentationContext(
            showExtensions: Preferences.shared.showExtensions,
            cutPaths: FileClipboard.shared.cutPaths,
            isSearch: location.isSearch,
            viewMode: viewSettings.viewMode,
            sort: viewSettings.sort,
            groupBy: viewSettings.groupBy,
            display: .current
        )
    }

    // MARK: Loading

    /// Re-reads the folder after something changed in it. A paste can report hundreds of changes;
    /// while a read is running they're folded into a single follow-up read instead of piling up.
    func refreshContents() {
        if case .folder = location, folderLoadInFlight {
            refreshQueued = true
            return
        }
        reload()
    }

    func reload(scrollToTop: Bool = false) {
        switch location {
        case .thisMac:
            thisMacController.reload()
        case .search(let root, let query):
            startSearch(root: root, query: query)
        case .folder(let url):
            loadGeneration += 1
            let generation = loadGeneration
            loadTask?.cancel()
            let showHidden = Preferences.shared.showHidden
            let sort = viewSettings.sort
            tagTask?.cancel()
            // The Trash view shows the Trash on every drive, like Explorer's Recycle Bin.
            // From the background-checked list, so opening the Trash never stats every drive here.
            let otherTrashFolders = url.isTrashFolder
                ? TrashService.shared.knownTrashFolders.filter { $0.lexicalPathKey != url.lexicalPathKey } : []
            folderLoadInFlight = true
            let busyTimer = DispatchWorkItem { [weak self] in
                if self?.loadGeneration == generation { self?.isBusy = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: busyTimer)
            loadTask = Task { [weak self] in
                let result: Result<[FileItem], Error>
                do {
                    var loaded = try await DirectoryLoader.load(url, showHidden: showHidden)
                    for folder in otherTrashFolders {
                        loaded += (try? await DirectoryLoader.load(folder, showHidden: showHidden)) ?? []
                    }
                    // Sorted here, off the main thread (20,000 names take a noticeable moment).
                    let unsorted = loaded
                    result = .success(await Task.detached(priority: .userInitiated) { unsorted.sorted(by: sort) }.value)
                } catch {
                    result = .failure(error)
                }
                busyTimer.cancel()
                guard let self, generation == self.loadGeneration else { return }
                self.isBusy = false
                self.folderLoadInFlight = false
                switch result {
                case .success(let loaded):
                    // The Trash view also watches the Trash on other drives (Finder may put items there).
                    self.watcher.watch([url] + otherTrashFolders)
                    self.listedTrashFolders = url.isTrashFolder ? [url] + otherTrashFolders : []
                    // Tags come in a second pass; until then items keep the tags they had (a refresh
                    // after a change in the folder doesn't blink them away).
                    let shown = self.itemsByPath
                    self.rawItems = shown.isEmpty ? loaded : loaded.map { item in
                        guard let old = shown[Self.itemKey(item.url)], !old.tags.isEmpty else { return item }
                        return item.withTags(old.tags)
                    }
                    self.contentHost.setMessage(nil)
                    self.applyItems(scrollToTop: scrollToTop, alreadySorted: sort == self.viewSettings.sort)
                    self.readTags(generation: generation)
                case .failure(let error):
                    self.handleLoadFailure(url, error: error)
                }
                if self.refreshQueued, case .folder = self.location {
                    self.refreshQueued = false
                    self.reload()
                }
            }
        case .archive(let url, let innerPath):
            loadGeneration += 1
            let generation = loadGeneration
            loadTask?.cancel()
            isBusy = true
            loadTask = Task { [weak self] in
                let result: Result<[FileItem], Error>
                do {
                    result = .success(try await ArchiveService.listItems(in: url, at: innerPath))
                } catch {
                    result = .failure(error)
                }
                guard let self, generation == self.loadGeneration else { return }
                self.isBusy = false
                switch result {
                case .success(let loaded):
                    self.rawItems = loaded
                    self.contentHost.setMessage(nil)
                    self.applyItems(scrollToTop: scrollToTop)
                case .failure(let error):
                    self.rawItems = []
                    let reason = (error as? ArchiveError)?.errorDescription
                    self.contentHost.setMessage([String(localized: "Arbor couldn't read this archive."), reason]
                        .compactMap { $0 }.joined(separator: "\n"))
                    self.applyItems()
                }
            }
        }
    }

    private func handleLoadFailure(_ url: URL, error: Error) {
        rawItems = []
        applyItems()
        let generation = loadGeneration
        // Whether the folder is gone is asked off the main thread: on a network share that stopped
        // answering, each check can wait as long as the failed load did.
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let fm = FileManager.default
            var nearest: URL?
            if !fm.fileExists(atPath: url.path) {
                // Deleted, renamed or ejected: go to the nearest folder that exists.
                var candidate = url.parentFolder
                while candidate.lexicalPathKey != "/", !fm.fileExists(atPath: candidate.path) {
                    candidate = candidate.parentFolder
                }
                nearest = candidate
            }
            DispatchQueue.main.async {
                guard let self, generation == self.loadGeneration else { return }
                if let nearest {
                    self.history.replaceCurrent(with: .folder(nearest))
                    self.displayLocation()
                } else {
                    self.showLoadError(error, in: url)
                }
            }
        }
    }

    private func showLoadError(_ error: Error, in folder: URL) {
        let nsError = error as NSError
        let isNoPermission = (nsError.domain == NSCocoaErrorDomain && nsError.code == NSFileReadNoPermissionError)
            || (nsError.domain == NSPOSIXErrorDomain && (nsError.code == Int(EPERM) || nsError.code == Int(EACCES)))
        if isNoPermission {
            // The way from the startup disk to the user's files leads through /Users: offer the home folder there.
            let home = FileManager.default.realHomeDirectory
            let wanted = folder.isSameItem(as: home.parentFolder) ? home : folder
            if SandboxAccess.isBlocked(wanted), SandboxAccess.mayRequest(wanted) {
                offerAccess(to: wanted)
            } else if Edition.isAppStore, folder.isTrashFolder {
                contentHost.setMessage(
                    [String(localized: "Arbor isn't allowed to read the Trash."), TrashService.privateTrashExplanation].joined(separator: "\n\n"),
                    button: (String(localized: "Open in Finder"), { TrashService.shared.openInFinder() }))
            } else if Edition.isAppStore {
                contentHost.setMessage(error.localizedDescription)
            } else {
                contentHost.setMessage(String(localized: "You don't currently have permission to access this folder.\n\nTo open it, give Arbor access in System Settings › Privacy & Security › Files and Folders (or Full Disk Access)."))
            }
        } else {
            contentHost.setMessage(error.localizedDescription)
        }
    }

    /// App Store edition: this folder needs the user's permission. Asks only when the button is pressed.
    private func offerAccess(to folder: URL) {
        contentHost.setMessage(
            String(localized: "Arbor needs your permission to open “\(Location.displayName(of: folder))”.\n\nArbor sees only the folders you allow. It remembers your choice, which includes everything inside the folder."),
            button: (String(localized: "Grant Access…"), { [weak self] in
                // The folder is read again through `.arborAccessChanged`.
                guard let chosen = SandboxAccess.requestAccess(to: folder), let self else { return }
                if let shown = self.location.scopeURL, shown.isSameItem(as: chosen) || shown.isWithin(chosen) { return }
                self.navigate(to: .folder(chosen.normalizedFolder))
            }))
    }

    private func startSearch(root: URL, query: String) {
        searchTask?.cancel()
        loadGeneration += 1
        let generation = loadGeneration
        rawItems = []
        isBusy = true
        applyItems(scrollToTop: true)
        let stream = SearchService.search(root: root, query: query, options: .current)
        searchPending = []
        searchFlush?.cancel()
        searchTask = Task { [weak self] in
            // Results arrive in batches of up to 250. Showing each one at once would redraw the list
            // hundreds of times for a big search, so they're collected and shown a few times a second
            // (more often while there are only a few, so the first hits appear right away). Results
            // held back are shown by a timer, so a slow walk doesn't hide them until the next batch.
            var lastShown = Date.distantPast
            for await batch in stream {
                guard let self, generation == self.loadGeneration, !Task.isCancelled else { return }
                self.searchPending += batch
                let interval: TimeInterval = self.rawItems.count < 500 ? 0.15 : 0.6
                let waited = Date().timeIntervalSince(lastShown)
                if waited >= interval {
                    self.flushSearchResults()
                    lastShown = Date()
                } else if self.searchFlush == nil {
                    let flush = DispatchWorkItem { [weak self] in
                        guard let self, generation == self.loadGeneration else { return }
                        self.flushSearchResults()
                        lastShown = Date()
                    }
                    self.searchFlush = flush
                    DispatchQueue.main.asyncAfter(deadline: .now() + (interval - waited), execute: flush)
                }
            }
            guard let self, generation == self.loadGeneration, !Task.isCancelled else { return }
            self.isBusy = false
            self.flushSearchResults()
            if self.rawItems.isEmpty, SandboxAccess.isBlocked(root), SandboxAccess.mayRequest(root) { self.offerAccess(to: root) }
        }
    }

    private func flushSearchResults() {
        searchFlush?.cancel()
        searchFlush = nil
        guard !searchPending.isEmpty else { return }
        let batch = searchPending
        searchPending = []
        addSearchResults(batch)
    }

    /// Adds search results: sorts just the new batch and merges it into the already sorted list.
    private func addSearchResults(_ batch: [FileItem]) {
        rawItems = items.merged(with: batch.sorted(by: viewSettings.sort), by: viewSettings.sort)
        applyItems(alreadySorted: true)
    }

    /// Search results aren't watched like a folder. After Arbor changes files (delete, move, rename,
    /// tags…), results from the folders it touched are read again, and ones that are gone are dropped.
    private func updateSearchResults(in folders: [URL]) {
        let changed = Set(folders.map(\.lexicalPathKey))
        guard !changed.isEmpty, rawItems.contains(where: { changed.contains($0.url.deletingLastPathComponent().lexicalPathKey) }) else { return }
        rawItems = rawItems.compactMap { item in
            changed.contains(item.url.deletingLastPathComponent().lexicalPathKey) ? FileItem(url: item.url) : item
        }
        applyItems()
    }

    /// Reads the Finder tags of the listed items in the background (a disk read per file, so it isn't
    /// part of the listing) and shows them if any changed.
    private func readTags(generation: Int) {
        let listed = rawItems
        tagTask = Task { [weak self] in
            let found = await DirectoryLoader.tags(of: listed)
            guard !Task.isCancelled, let self, generation == self.loadGeneration else { return }
            var changed = false
            // `items` is in the order shown, so the tagged list needs no sorting again.
            let tagged = self.items.map { item -> FileItem in
                let tags = found[item.url.path] ?? []
                guard tags != item.tags else { return item }
                changed = true
                return item.withTags(tags)
            }
            guard changed else { return }
            self.rawItems = tagged
            self.applyItems(alreadySorted: true)
        }
    }

    /// Sorts the loaded items and hands them to the current view.
    func applyItems(scrollToTop: Bool = false, alreadySorted: Bool = false) {
        items = alreadySorted ? rawItems : rawItems.sorted(by: viewSettings.sort)
        itemsByPath = Dictionary(items.map { (Self.itemKey($0.url), $0) }, uniquingKeysWith: { first, _ in first })
        presenter?.show(items: items, context: presentationContext(), scrollToTop: scrollToTop)
        applyPendingSelection()

        switch location {
        case .search:
            contentHost.setMessage(items.isEmpty ? (isBusy ? String(localized: "Searching…") : String(localized: "No items match your search.")) : nil)
        case .folder:
            if items.isEmpty {
                if contentHost.message == nil { contentHost.setMessage(String(localized: "This folder is empty.")) }
            } else {
                contentHost.setMessage(nil)
            }
        case .archive:
            if items.isEmpty {
                if contentHost.message == nil { contentHost.setMessage(String(localized: "This archive is empty.")) }
            } else {
                contentHost.setMessage(nil)
            }
        case .thisMac:
            break
        }
        selectionDidChange()
    }

    private func applyPendingSelection() {
        if !pendingSelection.isEmpty {
            if Date() > pendingSelectionDeadline {
                pendingSelection = []
            } else {
                let matched = pendingSelection.compactMap(listedURL(for:))
                if !matched.isEmpty {
                    presenter?.select(Set(matched), scroll: true)
                    pendingSelection = []
                }
            }
        }
        if let wanted = pendingRename, let rename = listedURL(for: wanted) {
            pendingRename = nil
            DispatchQueue.main.async { [weak self] in self?.presenter?.beginRename(rename) }
        }
    }

    /// The listed item's URL for `url`, found without asking the disk per item: by path, or for a path
    /// spelled another way (`/private/tmp` for `/tmp`) by name when `url` is in the folder shown.
    private func listedURL(for url: URL) -> URL? {
        if let item = itemsByPath[Self.itemKey(url)] ?? itemsByPath[url.lexicalPathKey] ?? itemsByPath[url.pathKey] { return item.url }
        guard let folder = location.folderURL, url.deletingLastPathComponent().isSameItem(as: folder) else { return nil }
        let name = url.lastPathComponent
        return items.first { $0.name == name }?.url
    }

    /// After a paste, drop or create, select the new items once they appear.
    func selectAfterOperation(_ urls: [URL], in folder: URL, rename: URL? = nil) {
        guard let current = location.folderURL, current.isSameItem(as: folder) else { return }
        setPendingSelection(Set(urls))
        pendingRename = rename
        reload()
    }

    /// Reflects a rename in the list right away, so a quick F2 never edits a stale name.
    func applyLocalRenames(_ pairs: [(from: URL, to: URL)]) {
        var changed = false
        // One lookup table instead of a scan per pair: renaming thousands of files in a big folder
        // would otherwise compare every pair with every item (and rebuild both paths each time).
        let indexByPath = PathIndex.make(rawItems.map(\.url))
        for pair in pairs {
            guard let index = indexByPath[pair.from.lexicalPathKey]
                    ?? (pairs.count == 1 ? rawItems.firstIndex(where: { $0.url.isSameItem(as: pair.from) }) : nil),
                  let renamed = FileItem(url: pair.to) else { continue }
            rawItems[index] = renamed
            changed = true
        }
        guard changed else { return }
        setPendingSelection(Set(pairs.map(\.to)))
        applyItems()
    }

    // MARK: Selection

    var selectedContentItems: [FileItem] {
        if location.isThisMac { return thisMacController.selectedItem.map { [$0] } ?? [] }
        return presenter?.selectedItems ?? []
    }

    func selectionDidChange() {
        let selection = selectedContentItems
        let files = selection.filter { !$0.isFolder }
        let size: Int64? = files.isEmpty ? nil : files.reduce(0) { $0 + ($1.size ?? 0) }
        let count = location.isThisMac ? thisMacController.itemCount : items.count
        statusBar.update(itemCount: count, selectedCount: selection.count, selectedSize: size)
        updateCommandStates()
        updateSidePane(selection: selection, totalCount: count)
        if QLPreviewPanel.sharedPreviewPanelExists(), let panel = QLPreviewPanel.shared(), panel.isVisible, panel.dataSource === self {
            prepareQuickLookURLs(for: selection, panel: panel)
            panel.reloadData()
        }
    }

    private func updateSidePane(selection: [FileItem], totalCount: Int) {
        guard !previewSplitItem.isCollapsed else { return }
        switch sidePaneMode {
        case .preview:
            previewPane.show(selection)
        case .details:
            detailsPane.show(selection, location: location, totalCount: totalCount)
        case .none:
            break
        }
    }

    func updateCommandStates() {
        var state = CommandState()
        let targets = targetURLs(nil)
        state.canCreate = location.folderURL != nil
        state.canCut = canPerform(#selector(cut(_:)), targets: targets)
        state.canCopy = canPerform(#selector(copy(_:)), targets: targets)
        state.canPaste = canPerform(#selector(paste(_:)), targets: targets)
        state.canRename = canPerform(#selector(renameSelection(_:)), targets: targets)
        state.canShare = !targets.isEmpty
        state.canDelete = canPerform(#selector(moveToTrash(_:)), targets: targets)
        state.previewVisible = !previewSplitItem.isCollapsed && sidePaneMode == .preview
        state.detailsVisible = !previewSplitItem.isCollapsed && sidePaneMode == .details
        commandBar.update(state)
    }

    // MARK: View settings

    func setViewMode(_ mode: ViewMode) {
        viewSettings.viewMode = mode
        FolderViewStore.shared.save(viewSettings, for: location)
        statusBar.viewMode = mode
        guard !location.isThisMac else { return }
        installPresenter()
        presenter?.show(items: items, context: presentationContext(), scrollToTop: false)
    }

    func setGroupBy(_ key: GroupKey) {
        viewSettings.groupBy = key
        FolderViewStore.shared.save(viewSettings, for: location)
        applyItems()
    }

    func setSort(_ sort: SortOrder) {
        viewSettings.sort = sort
        FolderViewStore.shared.save(viewSettings, for: location)
        applyItems()
    }

    static var currentListingSignature: String {
        let prefs = Preferences.shared
        let options: [FolderOption] = [.showHidden, .hideProtectedSystemFiles, .hideEmptyDrives,
                                       .searchSystemDirectories, .searchCompressedFiles, .searchFileContents]
        return options.map { prefs[$0] ? "1" : "0" }.joined()
    }

    /// Most settings only change how items look; those just redraw. Only settings that change which
    /// items are listed (hidden files, protected files, search scope) read the folder again.
    private func preferencesChanged() {
        applyMenuBarVisibility()
        applyStatusBarVisibility()
        updateChrome()
        let count = location.isThisMac ? thisMacController.itemCount : items.count
        updateSidePane(selection: selectedContentItems, totalCount: count)
        let signature = Self.currentListingSignature
        // A folder showing a message (no access yet) is read again: access may just have been granted.
        if signature != listingSignature || location.isThisMac || (contentHost.message != nil && !location.isSearch) {
            listingSignature = signature
            reload()
        } else {
            applyItems()
        }
    }

    // MARK: Panes

    func setNavigationPaneVisible(_ visible: Bool) {
        navigationSplitItem.animator().isCollapsed = !visible
        if !isSecondary { Preferences.shared.showNavigationPane = visible }
    }

    func setSidePane(_ mode: SidePaneMode) {
        sidePaneMode = mode
        if !isSecondary {
            Preferences.shared.showPreviewPane = mode == .preview
            Preferences.shared.showDetailsPane = mode == .details
        }
        switch mode {
        case .none:
            previewSplitItem.animator().isCollapsed = true
        case .preview:
            sidePaneHost.show(previewPane)
            previewSplitItem.animator().isCollapsed = false
            previewPane.show(selectedContentItems)
        case .details:
            sidePaneHost.show(detailsPane)
            previewSplitItem.animator().isCollapsed = false
            let count = location.isThisMac ? thisMacController.itemCount : items.count
            detailsPane.show(selectedContentItems, location: location, totalCount: count)
        }
        updateCommandStates()
    }
}
