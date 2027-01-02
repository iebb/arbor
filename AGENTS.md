# Arbor — notes for agents and contributors

Arbor is a native macOS (Swift + AppKit, no SwiftUI) file manager that recreates the Windows File
Explorer experience. `README.md` is the user-facing feature list, `DESIGN.md` is the visual and
AppKit layout design system, and this file is the working context: how the code is laid out, how
to build/test/release, decisions already made, and what's unfinished.

## Ground rules from the maintainer

- Commit directly on `master` (the default branch). No pull requests. Push only when asked.
- Commit messages are plain prose; **no `Co-Authored-By` or other AI attribution trailers**.
- Tagging `vX.Y.Z` publishes a public, signed release — only when the maintainer asks.
- The repo is public (MIT). Never commit secrets, local paths or key IDs.

## Build, run, test

Requires Xcode 16+ (developed on Xcode 27.2; CI uses the runner's Xcode 26.x) and XcodeGen.
`Arbor.xcodeproj` is generated from `project.yml` and git-ignored — **run `xcodegen generate` after
adding or removing a source file**, or the new file won't compile.

```bash
make run        # xcodegen + Debug build + open
make test       # unit tests (ArborTests, 178 tests in ArborTests/)
xcodebuild -project Arbor.xcodeproj -scheme "Arbor App Store" -configuration Release build
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor /some/folder   # open at a folder
```

Pass `-AppleLanguages "(ja)"` to run in Japanese. Clean builds must have zero warnings.

Checking UI changes: launch the app and drive it with `osascript` (System Events key codes) and
`screencapture -l <windowID>`. Gotchas: with a Japanese input source active, `keystroke` text may not
reach fields; ⌘, works as `key code 43 using {command down}`; NSAlerts are separate windows; reset any
`defaults write io.github.iebb.arbor …` you set while testing.

## Linked-folder enumeration

`DirectoryLoader` retries enumeration through the resolved target only when Foundation reports POSIX `ENOTDIR` for a symbolic-link path. Returned children retain the requested path, including in navigation-tree expansion. Other errors still propagate from the main folder loader. `LinkedDirectoryTests` covers linked folders, hidden entries, normal folders, regular-file errors and broken links. Run it with `xcodebuild -project Arbor.xcodeproj -scheme Arbor -destination 'platform=macOS,arch=arm64' -only-testing:ArborTests/LinkedDirectoryTests test CODE_SIGNING_ALLOWED=NO`.

## Layout

```
Arbor/App/        AppDelegate (windows/tabs, Explorer key monitor, launch), MainMenu, BrowserWindowController
Arbor/Core/       Pure, unit-tested model: FileItem, Location (+ FileManager.realHomeDirectory),
                  NavigationHistory, ViewSettings (view modes, sort, GroupKey + FileGrouping),
                  NameGenerator, Format, PathResolver, Preferences (FolderOption enum = every Folder
                  Options setting), FolderViewStore (per-folder layout), RecentItems
Arbor/Services/   DirectoryServices (loader, watcher, search, volumes, ProtectedFiles), FileOperations
                  (FileOp/FileChange/engine), FileOperationService (undo, progress, conflict dialogs),
                  TransferPlanner (copy/move/merge planning), FileClipboard, ThumbnailProvider,
                  NetworkLocations (NetFS mounting, mapped drives), GlobalHotKey (+ LoginItem),
                  Distribution (Edition, SandboxAccess, Sparkle Updater)
Arbor/UI/Browser/ BrowserViewController = one tab; +Commands (every action + validation), +Menus,
                  +Delegates (Explorer key map, Quick Look, address/command bar, tree, This Mac)
Arbor/UI/…        AddressBar, CommandBar (+ status bar), NavigationPane (lazy tree), Content
                  (ItemPresenter protocol; Details table; icon grid for the other 7 layouts; This Mac;
                  preview pane), Panels (Properties, Folder Options, welcome page, progress)
Arbor/Resources/  Assets, ja.lproj/Localizable.strings, ArborAppStore.entitlements
scripts/          make-icon.swift, sign-and-notarize.sh, appstore-upload.sh
packaging/        homebrew/arbor.rb (cask template), appstore/listing.json (App Store texts in 20 languages; limits:
                  subtitle 30, keywords 100, promotional text 170 characters; claim only what works in the sandbox)
```

## Design decisions to keep

- **One command path.** Menu bar, command bar, context menus and keys all call `BrowserViewController`
  actions; enablement lives in `canPerform`. Context-menu items carry target URLs in `representedObject`.
- **Views are swappable** behind `ItemPresenter`. Details uses table rows with group-header rows;
  the icon grid uses collection-view sections whose flat `items` array is in *group order*.
- **File changes are data.** Every `FileOp` yields a `FileChange` with an inverse → app-wide undo/redo.
  `TransferPlanner` is pure (questions go through closures) so merge/conflict logic is unit-tested.
  Folder merge asks only for the top folder; nested folders merge silently, as in Explorer.
- **Data safety rules** (each has a regression test in `ArborTests/DataSafetyTests.swift`):
  - Nothing is ever deleted or overwritten without the user choosing it. Archive creation refuses an
    existing name (`ArchiveService.checkDestination`); the service asks and *trashes* the old item.
  - Working folders (`.arbor-extract-…`, `.arbor-compress-…`, `.arbor-rotate-…`) are recorded in
    `StagingRegistry`; the next launch removes any a crash left behind (only names with those prefixes).
    Opening an entry extracts into one preview folder per archive, removed at quit. Those copies are
    Locked (`PreviewCopies`), like Explorer's read-only copies, so apps offer Save As; a copy someone
    unlocked goes to the Trash instead of being erased.
  - Split archives (`x.7z.001…`, `x.zip` + `x.z01…`) are joined once into the preview folder
    (`ArchiveService.singleFile(for:)`) and then handled like any other archive.
  - Extraction always goes into a fresh hidden `.arbor-extract-…` staging folder; Extract Here and
    single-entry extraction then move items into place via `transfer(…, stagingFolder:)`, which gives
    conflict prompts and records them as `.created` so Undo trashes them.
  - Before replacing or trashing based on a path, compare files with `refersToSameFile(as:)` /
    `isWithin(_:)`, not `isSameItem` (letter case and symlinked folders).
  - `pathKey` (standardizing) drops a leading `/private` only while the path exists — never use it to
    compare a path that has just been moved with one that still exists.
  - Pass file names to zip/tar/7z through `ArchiveService.fileArguments`; archive entry names through
    `unzipPattern` or after `--`.
  - Compression writes into a hidden `.arbor-compress-…` folder next to the destination and moves the
    finished archive (every split part) into place, so a failed or cancelled run leaves nothing. A
    password or split size the format/engine can't honour throws (`ArchiveError.passwordUnsupported`)
    instead of being dropped. Password ZIPs use 7-Zip's AES-256 when 7-Zip is installed (extraction then
    uses 7-Zip too; macOS unzip can't read AES), otherwise ZipCrypto, and the dialog says so.
  - Encrypted entries throw `ArchiveError.passwordRequired` (unzip reports it only by exit code 82/5;
    81 is AES or a method it lacks, retried with 7-Zip). Callers ask through
    `FileOperationService.withArchivePassword` (or `extractingWithPassword` off the main thread), and
    `ArchivePasswords` keeps the password in memory for the session, so each archive asks once.
  - Archive tools run through `ArchiveService.execute`: Cancel works via `ArchiveCancellation.$current`
    (a task-local the service reads), and failures carry the tool's own message (`ArchiveError.toolFailed`).
  - Deleting a standard folder (`DragDrop.isProtected`: Documents, Desktop, iCloud Drive…) asks first, and
    Delete on a pinned Quick access node only unpins it (`DeletePlan`).
  - Properties writes nothing until OK or Apply (`PropertiesDraft`; unlock first, lock last), and the
    permission boxes keep setuid, setgid and sticky (`PropertiesDraft.mode`).
  - Multi-step renames use `applyAllOrNothing` (rolls back on failure). Independent batches (Delete,
    Undo) use `continueOnError` so one bad item doesn't lose the rest.
- **Free space:** macOS reports 0 "important usage" space on FAT32 and exFAT, so read it through `VolumeInfo.available`.
- **Search never downloads cloud files:** contents are skipped for files with the dataless flag (`SearchService.isOnlyInCloud`).
- **Folder access in the store edition** (`SandboxAccess`): ask only when the user opens a folder or changes something
  in it, for that folder only, and keep requests to a minimum. Never ask at launch or for the startup disk: App Review
  rejected 1.0.0 for that (guideline 2.4.5(v)). A system folder is asked for only when the user's action needs it and
  macOS would then allow it (`mayRequest`: an administrator adding to /Applications, but never a change in /Library). A folder that can't be read shows a message with a Grant Access… button
  (`offerAccess(to:)`); anything that writes calls `ensureAccess` first (`run`, `runNow` and `transfer` already do).
  "/", /Applications, /Library and /Volumes can be listed without asking, and so can This Mac, which is why windows
  open there until the home folder is allowed. The sandbox answers `EPERM`; other errors are ordinary permissions.
  **Never ask for the Trash** (`mayRequest`): macOS opens the panel at the home folder instead, and even with the home
  folder allowed the Trash stays closed. The Trash view and Empty Trash explain that and offer Open in Finder, which
  works only by revealing a file inside the Trash (`TrashService.openInFinder`; opening the folder itself fails). When
  the user picks another folder than the one asked for, `confirm(_:insteadOf:)` names it before anything is saved; Return
  does nothing there. A folder that can't be listed isn't an empty one (`DirectoryLoader.isUnreadable`): it keeps its
  arrow in the tree, expanding it opens it, and sizes say Unknown. 7-Zip can't run in the sandbox, so passwords work
  for ZIP only.
  Allowing a folder posts `.arborAccessChanged`. A bookmark that can't be opened stays saved and is tried again when
  a drive mounts.
- **Default file manager.** `DefaultFileManager` sets the global `NSFileViewer` default (what other apps'
  "Show in Finder" opens) and asks Launch Services to open `public.folder` with Arbor. Recent macOS refuses
  the folder part with `paramErr` (-50), so treat that as expected, not as an error.
- **File operations look and behave like Explorer's** (the maintainer wants Windows UI wherever possible):
  - `FileOperationService.run` measures the work first, then shows `ProgressWindowController`
    ("34% complete", Pause / Cancel, More details with a speed graph, time and items remaining).
  - Copies and cross-drive moves go through `FileCopier` (`copyfile` with a progress callback, cloning on
    APFS). Cancel removes what the copy wrote; it never writes into an existing item. In a folder copy,
    stopping works only from the per-file callbacks, so the callback returns `COPYFILE_QUIT` on every stage.
  - Same-drive moves use `renamex_np(RENAME_EXCL)`; FAT/exFAT and many network shares return ENOTSUP, so
    they fall back to check-then-`rename`.
  - Undo / Redo run in the background via `registerReversal`: the opposite step is registered at once
    (NSUndoManager needs that while undoing) and filled in when the work finishes.
  - Conflicts use `ConflictDialogs.swift`: Explorer's "Confirm Folder Replace", one "Replace or Skip
    Files" question for all file clashes (the planner collects them via `resolveFiles`), the side-by-side
    "File Conflict" comparison, and a permanent-replace warning on drives without a Trash
    (`FileOpEngine.volumeHasTrash`, which must be given a folder on the drive).
  - Archive passwords on the tools' command lines are accepted by the maintainer as fine.
  - The Trash covers every drive, like the Recycle Bin: `TrashService.trashFolders` is ~/.Trash plus
    `<drive>/.Trashes/<uid>` on local drives, `isTrashFolder` recognises both from the path, and the Trash
    view lists them together. Empty Trash and Shift+Delete use `continueOnError` and keep Put Back
    records for items they couldn't erase. Put Back records are saved once per operation and the oldest
    are dropped first (`TrashService.record(_:)`). A Trash Arbor can't read (no Full Disk Access) counts
    as not empty, and Empty Trash explains what's needed; it lists the Trash folders in the background.
- **Large folders stay fast** (`ArborTests/PerformanceTests.swift`; checked by hand on 20,000 files):
  - Code that runs per selected item or per redraw (command validation, menus, `isTrashFolder`,
    `isVolumeRoot`) must not touch the disk: use `lexicalPathKey`, the cached home/Trash paths,
    `VolumeService.isMountPoint` and `knownItem(for:)` (the loaded `FileItem`) instead of `pathKey` or
    `FileItem(url:)`. `pathKey` stats the disk; `FileItem`'s `==`/`hash`, the presenters' row matching
    (`rowKey` / `pathKeys` / `matcher(for:)`) and `IconCache` keys are lexical.
  - A folder listing fetches only cheap resource keys. The type and its description come from
    `TypeCache` (asked once per extension, cleared on activation and default-app changes), Finder tags
    in a second pass after the folder is shown (`DirectoryLoader.tags(of:)`), and the sort runs in the
    load task. Cells make their checkbox with `NSButton.cellCheckBox()` (no size-to-fit per cell).
  - Watcher events and folder-change notifications go through `refreshContents()`, which runs at most one
    load at a time plus one queued follow-up. A preference change reloads only when `listingSignature`
    (what decides which files are listed) changed; otherwise it re-presents the items it has.
  - Search results are merged into the sorted list (`merged(with:by:)`), never re-sorted per batch.
    They aren't watched; `.arborFoldersChanged` re-reads results in the touched folders and drops gone ones.
  - `VolumeService.mountedVolumes()` reads the drive list synchronously only once; after that it returns
    the cached list and refreshes in the background (a dead network share can't hang the main thread).
    Use it, not `mountedVolumeURLs` with resource keys, on the main thread.
  - Archive listings are cached per archive (keyed by `stat` mtime/size/inode) so folder clicks inside a
    big archive don't re-run zipinfo/tar.
  - Thumbnail requests return a `Ticket`; cells cancel it when reused or scrolled away. Thumbnails are
    keyed by path, size and modification date, so a changed file never shows its old picture.
  - `DragDrop.operation` is computed once per drag session and folder (AppKit asks on every mouse move).
- **Drag and drop** (`DragDrop` in `UIKitExtras.swift`): the home folder, Trash, drives and the standard
  home folders (`DragDrop.isProtected`) can't be dragged into a move or to the Trash; a copy (another drive,
  or ⌥) still works (`DragDrop.decide`). Dragging many archive entries out extracts them in one tool run
  (`ArchiveDragBatch`), split over several runs when the names would pass the command-line limit
  (`ArchiveService.argumentChunks`). A batch belongs to one drag session (the presenters call
  `sessionBegan` / `sessionEnded`); one dropped nowhere is discarded, and copies the receiver doesn't ask
  for within two minutes are removed. The extraction shows a progress window with Cancel. Promised files from other apps have no time limit; a progress window with Cancel
  appears instead, and what arrives after Cancel is dropped with its staging folder.
  Entries in an archive view are dragged as file promises (`ArchiveEntryPromiseProvider`) that extract
  where they're dropped; promised files dropped on Arbor go through a staging folder and `transfer`.
- **Rotate** is a `FileOp` (`.rotate`, undoable). JPEG/HEIC/TIFF only get a new orientation tag
  (`ImageRotator`, set through `CGImageMetadata`; a plain dictionary is rejected) so nothing is
  re-compressed; other formats go through `sips`. The new file is swapped in with `rename`.
- **Nothing may set a minimum width for the window** beyond its panes (it grows to fit and saves the size).
  The command bar drops names, then moves buttons into ⋯ (`CommandBarPlan`, pure); the search box gives way
  (constraints below `windowSizeStayPut`); the message label wraps. `WindowFrame.fitted` puts a restored
  window back on the screen. A new command bar button needs a `CommandBarItem` and its ⋯ menu item.
- **Dual Pane's right half** (`BrowserViewController.isSecondary`) never saves its navigation pane or split.
- **Archive entries have no path:** `url.path` is empty for every one, so look them up by `itemKey` or
  `lexicalPathKey` (the whole address), never by `path` or `pathKey`. Their icons come from their type.
- **Welcome page** (`WelcomeWindowController`): shown once, only to new users (`Welcome.shouldShow` looks for a
  saved window, window list or folder access). Its looks apply at once; the check boxes wait for Get started. In
  the store edition it only says that Arbor asks when a folder is first opened.
- **Right-to-left:** AppKit doesn't mirror an app that only runs in Arabic, so `TextDirection.applyAtLaunch`
  writes or removes `AppleTextDirection` and `NSForceRightToLeftWritingDirection` before AppKit starts. Views laid
  out by hand must check `isRightToLeft`, text needs `leadingAlignment` (not `.left` or `.natural`), and nothing may assume the
  first table column is on the left (`ExplorerTableView.contentSpan`). Use `chevron.forward` / `arrow.backward` symbols.
- **Window buttons:** `.windowsCaptionButtons` (off by default) hides the traffic lights and adds
  `CaptionButtonsController`, a `.trailing` title-bar accessory drawn like Windows 11. Its
  `layoutAttribute` must be set in `init` — set later, AppKit adds an empty band under the title bar.
  Testing tip: `defaults write io.github.iebb.arbor …` goes to the old sandbox container when one exists;
  pass the setting as a launch argument (`-WindowsCaptionButtons YES`) instead.
- **Network drives** (`NetworkLocations`): `webdav(s)://` becomes `http(s)://`, which is mounted as WebDAV
  (`mounting(for:)`). AFP is offered only when this macOS still has its NetFS plugin; vnc opens in Screen
  Sharing. Mount errors carry the reason (`failureReason`), and a mapped drive is saved only after it connects.
- **The Trash's empty state** is checked in the background (`TrashService.refreshEmptyState`, kept current
  by a watcher on every drive's Trash, drive changes and app activation). `isEmpty` and `knownTrashFolders`
  are cached for validation, the tree icon and the Trash view, which watches all of them. Eject unmounts
  in the background.
- **Mouse buttons 4/5 and trackpad swipes** go Back/Forward (local event monitor in `AppDelegate`).
  Drops on the Trash view trash the items; archive entries can't be dropped onto archive-view folders.
- **Services come from installed apps.** `MacServices` scans `NSServices` in the Services and Applications
  folders (cached; re-read in the background at most every 30 s, so a right-click never waits on it), keeps file Services whose required context allows any app, Arbor, or Finder (Arbor
  replaces Finder), and skips ones turned off in the `pbs` domain's `NSServicesStatus`. Don't add app names,
  bundle IDs or app-specific menus; keep parsing and filtering in pure functions so they stay unit-tested.
- **Right-click menu layout.** `Preferences.contextMenuStyle` picks grouped, classic or compact, and
  `ContextMenuModel` holds the decisions. The compact menu is filtered from the full one by action selector
  and menu item `identifier`, so give a new submenu an identifier if it belongs in the short menu.
- **Open with and Services in menus** ask Launch Services once per distinct type in the selection
  (`OpenWithService.representatives`), never once per item, so right-clicking 20,000 files stays instant. Their
  submenus are `LazyMenu`s: apps and icons are looked up only when the submenu opens. Icon-only buttons get
  their VoiceOver name from the tooltip (`HoverButton.spokenName`).
- **Explorer keys** are handled by an app-level key monitor only when no text field is editing. Every
  key that runs a command checks `canPerform` first (as the menus do), and the actions check it again.
  Home/End/Page Up/Page Down (Shift extends from an anchor) go through `SelectionMove`; Shift+F10 opens
  the context menu at the selection; ⌘-scroll steps through layouts (Explorer's Ctrl+wheel).
  Space (Quick Look) and This Mac's arrow keys act only when the file list or the page has focus, so a
  focused button keeps them with Full Keyboard Access.
  Letter shortcuts match the letter the layout types (`KeyCode.letter`), never the key position, so
  Dvorak/AZERTY work; only layouts without Latin letters fall back to the US position. F6 swaps panes in
  dual pane, otherwise cycles address bar → navigation pane → file list (`FocusArea`). This Mac's tiles
  take arrow keys and type-to-select (`TileNavigation`) and are VoiceOver buttons.
- **Settings** are `FolderOption` cases (raw value = UserDefaults key). Folder Options edits a draft
  and applies on OK/Apply only what was edited there (`FolderOptionsDraft.rebased`), so changes made elsewhere survive. Option changes post `.arborPreferencesChanged`.
- **Never use `homeDirectoryForCurrentUser` or `urls(for:in: .userDomainMask)` directly** — in the
  sandboxed build they point into the app container. Use `FileManager.realHomeDirectory` and
  `userFolderURL(_:)`.
- **No special knowledge of any app.** Right-click actions come only from what installed apps declare to
  macOS (Launch Services document types for Open with). Don't add app names, bundle IDs or app-specific
  menus. `OpenWithService` builds the Open with list; keep its decisions in pure functions like `merge` so
  they stay unit-tested. Pinned and hidden apps are kept per type key (lowercased extension, type
  identifier without one, `folder`) in `OpenWithPins`, matched by bundle ID so they survive an app moving.
  macOS can't clear a default app, so the default a type had before Arbor first changed it is kept in
  `DefaultAppRecords`, and "Remove default" switches back to it.
- **Localization:** wrap every visible string in `String(localized:)` and add it to
  `Arbor/Resources/ja.lproj/Localizable.strings`. Keys use `%@` for String values and `%lld` for
  integers (match what Swift generates); reorder with `%1$@`. Japanese follows Windows 11 Explorer's
  Japanese wording (新規作成, 切り取り, 貼り付け, 一覧, フォルダー オプション…).
  When one English word needs two translations (the Details *layout* vs the Properties *tab*, Windows'
  window-button names), use a context key with a default: `String(localized: "viewMode.details",
  defaultValue: "Details")`. The README is translated into all 19 languages in `docs/i18n/`; update
  them when README.md changes (UI names there must match each `Localizable.strings`).

## Two editions

| | `Arbor` target → `Arbor.app` | `Arbor App Store` target → `ArborAppStore.app` |
| --- | --- | --- |
| Distribution | GitHub releases, notarized | Mac App Store |
| Sandbox | no | yes; asks for a folder when it is first opened, kept as a security-scoped bookmark (`SandboxAccess`) |
| Updates | Sparkle (only if built with `SPARKLE_PUBLIC_KEY`) | App Store; Sparkle not linked |
| Compile flag | — | `APPSTORE` (`Edition.isAppStore`) |

The store edition ("Arbor Files", App Store ID 6840088795, https://apps.apple.com/app/arbor-files/id6840088795)
has been on sale since 2026-12-18. The download uses bundle ID `io.github.iebb.arbor`; the store edition is `ad.neko.arbor` (its App Store
Connect record and the "Arbor Files Mac App Store" profile). Both show the name "Arbor". The store target has a
different *product* name on purpose: when both were `Arbor.app`, Xcode 26's test runner launched the
store build as the unit-test host and CI failed with "Could not launch ArborTests … no such file".
`ArborTests` sets `TEST_HOST` explicitly.

## Releases and signing

- Signing team: **Kitta Ltd (7P8CLHDH5G)**, using its existing *Developer ID Application* certificate.
  The private key and the App Store Connect API key live only on the maintainer's Mac and in GitHub
  secrets.
- `.github/workflows/ci.yml`: every push/PR runs the tests and builds both editions, and fails if Arbor's
  own sources produce a compiler warning.
- `.github/workflows/testflight.yml`: build number is `X*1000000+Y*1000+Z.<run>.<attempt>` so re-runs
  never collide. On a `v*` tag, archives the store edition, uploads it and submits it
  to the "Public Beta" external TestFlight group for beta review (`scripts/testflight-distribute.py`).
- `.github/workflows/release.yml`: on a `v*` tag, it tests, builds with `MARKETING_VERSION` from the tag,
  then (if the secrets exist) signs, notarizes, staples, signs the zip for Sparkle and publishes
  `Arbor-X.Y.Z.zip`, `.sha256` and `appcast.xml`. The build number comes from the tag
  (X*1000000 + Y*1000 + Z), and the appcast is published only for a notarized build. Without secrets it falls back to ad-hoc builds.
- Repository secrets: `DEVELOPER_ID_P12`, `DEVELOPER_ID_P12_PASSWORD`, `NOTARY_KEY`, `NOTARY_KEY_ID`,
  `NOTARY_ISSUER`, `SPARKLE_PRIVATE_KEY`. Variables: `SIGN_IDENTITY`, `SPARKLE_PUBLIC_KEY`.
- Sparkle feed: `https://github.com/iebb/arbor/releases/latest/download/appcast.xml`. The Sparkle
  private key is also in the maintainer's login keychain (account `io.github.iebb.arbor`); losing it
  means existing installs can't verify future updates.
- `scripts/sign-and-notarize.sh` reproduces the signing locally (it was verified: Apple accepted the
  notarization and Gatekeeper reports "Notarized Developer ID").
- On Kitta's App Store Connect account the bundle ID is registered and a Mac App Store profile named
  "Arbor Mac App Store" exists.

## Open work

1. **Homebrew tap (`iebb/homebrew-tap`):** Live at `iebb/homebrew-tap` (`brew install --cask iebb/tap/arbor`), synced automatically via `.github/workflows/update-arbor.yml` (scheduled every 30 min + immediate dispatch if `HOMEBREW_TAP_TOKEN` is set in `iebb/arbor`).
2. **Never tested by hand:** drag and drop (within Arbor and with Finder, including dragging out of an
   archive), the Trash on an external drive, right-click menus, Properties window, mounting a real SMB or WebDAV share, Sparkle updating from one signed release to the next.
3. Future ideas: PowerRename regex batch dialog, async subfolder sizes column, Git status badges.
