<div align="center">

# Arbor

**The Windows File Explorer experience, built natively for macOS.**

**English** · [简体中文](docs/i18n/README.zh-Hans.md) · [繁體中文](docs/i18n/README.zh-Hant.md) · [日本語](docs/i18n/README.ja.md) · [한국어](docs/i18n/README.ko.md) · [Español](docs/i18n/README.es.md) · [Français](docs/i18n/README.fr.md) · [Deutsch](docs/i18n/README.de.md) · [Português (Brasil)](docs/i18n/README.pt-BR.md) · [Italiano](docs/i18n/README.it.md) · [Русский](docs/i18n/README.ru.md) · [Nederlands](docs/i18n/README.nl.md) · [Polski](docs/i18n/README.pl.md) · [Türkçe](docs/i18n/README.tr.md) · [Українська](docs/i18n/README.uk.md) · [Tiếng Việt](docs/i18n/README.vi.md) · [ไทย](docs/i18n/README.th.md) · [Bahasa Indonesia](docs/i18n/README.id.md) · [Svenska](docs/i18n/README.sv.md) · [العربية](docs/i18n/README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Real Cut & Paste (`⌘X` / `⌘V`) · `Enter` to open · `F2` to rename · Direct-input address bar · Built-in 7z/ZIP/TAR manager · Dual-Pane mode · Trash & Finder Tags · 20 languages · Native AppKit speed

<br/>

**[Download Latest Release](https://github.com/iebb/arbor/releases/latest)** · **[Website](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[TestFlight Public Beta](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Arbor Details view with Details pane](docs/screenshots/details-en.png)

</div>

---

## Why Arbor?

Switching from Windows to macOS often means relearning decades of file-management muscle memory. **Arbor** brings the full Windows 11 File Explorer workflow to Mac — written from scratch in **Swift and AppKit** (no Electron, no web views) so it stays fast, lightweight, and native with macOS tabs, Quick Look, Finder drag-and-drop, and Dark Mode.

- **Familiar muscle memory:** `⌘X` / `⌘V` really cuts and moves files (with dimmed cut items and `Esc` to cancel), `Enter` opens, `F2` renames (selecting only the base name), and `Backspace` goes back.
- **Full Explorer layout:** Folder tree on the left, clickable breadcrumb bar with direct path & `cmd`/`zsh` input, optional in-window menu bar, Dual-Pane mode (`⌥⌘2`), 8 icon/list/details/content layouts, collapsible groups, Preview & Details panes, and status bar.
- **Built-in archives & power tools:** Compress and extract `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz`, and `.tar` with a 7-Zip–styled **Add to Archive** dialog, double-click archives to browse inside as folders, dynamic **New ▸** menu, and multi-tab **Properties** (editable filename, EXIF, SHA-256/MD5 checksums, POSIX permissions).
- **20 languages:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska, and العربية — switchable in Settings with authentic Windows 11 File Explorer wording.

---

## Screenshots

| Large Icons & Details Pane (Dark Mode) | Folder Options (Settings) |
| :---: | :---: |
| ![Arbor Dark Mode Photos](docs/screenshots/photos-dark-en.png) | ![Arbor Folder Options](docs/screenshots/settings-en.png) |

| Collapsible Groups | Properties Dialog |
| :---: | :---: |
| ![Arbor Collapsible Groups](docs/screenshots/grouped-en.png) | ![Arbor Properties](docs/screenshots/properties-en.png) |

<div align="center">

![Arbor This Mac view](docs/screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Simplified Chinese Screenshots</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](docs/screenshots/details-zh.png) | ![Arbor 中文深色模式](docs/screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](docs/screenshots/settings-zh.png) | ![Arbor 属性](docs/screenshots/properties-zh.png) |

</details>

---

## Features

### Window & Navigation
- **Native macOS tabs & Dual-Pane mode** — `⌘T`, tab bar `+`, `⇧⌘T` Reopen Closed Tab, Duplicate Tab, Close Other Tabs, or **middle-click** any folder; toggle tabs off in Settings if you prefer single-folder windows. Split any window side-by-side with `⌥⌘2` (`F6` switches focus), or enable the optional classic **in-window menu bar** below the title bar.
- **Direct-input breadcrumb address bar** — Back, Forward, Up, and Refresh buttons; clickable path segments with subfolder dropdowns; automatic `«` overflow menu; right-click Back/Forward for history. Click empty space (or press `⌘L` / `⌥D` / `F4`) to type paths with inline folder autocomplete (`~`, relative paths, quoted paths, `This Mac`, `Trash`, `\\server\share`, `smb://…`) or run `cmd` / `zsh` to open Terminal in the current folder.
- **Spotlight-backed search & filters** — Searches the current folder and subfolders as you type using Spotlight (`MDQuery`) with automatic filesystem fallback for unindexed volumes, hidden items, and ZIP archives. Supports wildcards (`*.pdf`, `IMG_????.jpg`) and filter syntax (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Navigation pane & Trash** — Home, iCloud Drive, pinned Quick access folders, frequent folders, This Mac › drives › folders, and **Trash** (browse deleted items, **Put Back** to original folder, drag-and-drop to trash, and **Empty Trash…**).
- **Command bar & status bar** — `New ▾` · Cut · Copy · Paste · Rename · Share · Delete · `Sort ▾` · `View ▾` · `⋯` · Preview · Details, plus live item count, selection count/size, and quick Details / Large Icons toggles.

Folder shortcuts (symbolic links), including OneDrive shortcuts into macOS CloudStorage, can be browsed without replacing the shortcut path in the address bar. This is folder browsing, not sync-status or cloud-management support.

### Views & Panes
- **All 8 Explorer layouts** (`⌃⇧1`…`8`, smooth zoom with `⌘+` / `⌘−`) — Extra large, Large, Medium, and Small icons, List, **Details**, Tiles, and **Content**. Every folder remembers its own layout, sort order, and grouping.
- **Details view & empty-space UX** — Name (with native **Finder Tag color dots**), Date modified, Type, Size (in KB, like Explorer), Tags, Date created, and Folder (in search results). Natural sorting (`file2` before `file10`), folders grouped first, column show/hide, drag-to-reorder, and *Size All Columns to Fit*. Clicking, right-clicking, or marquee-dragging past the last column acts as empty folder space, just like Windows Explorer.
- **Collapsible groups** — Group by Name, Date modified (*Today*, *Yesterday*, *Last week*…), Type, or Size (*Tiny*, *Small*, *Medium*…). Click any group header to collapse/expand, or right-click to collapse/expand all.
- **Preview pane (`⌥P`) & Details pane (`⌥⇧P`)** — Quick Look preview pane, or Windows 11–style Details pane showing large thumbnails, file type, exact byte size, live folder size & item count, Finder tags, image/video dimensions, audio/video duration, PDF page count, dates, and location.
- **This Mac** — Quick overview of user folders, mounted drives with rounded capacity bars, mapped network locations, and Favorites.

### File Operations & Archives
- **True Cut, Copy & Paste** — Works with Finder through the system clipboard; cut items are dimmed until pasted (press `Esc` to cancel). Supports **Paste alias** and `name - Copy.ext` naming when pasting in place.
- **Smart conflict handling & folder merge** — Replace, Skip, or Keep Both with *Do this for all*. Existing folders can be merged (asks once at the top level; nested folders merge silently and only prompt on clashing files).
- **Drag and drop** — Same volume moves, different volume copies; hold `⌥` to copy or `⌘` to move. Works within Arbor, across tabs/panes, onto Trash in the sidebar, and with Finder.
- **Services from installed apps** — The right-click menu has a **Services ▸** submenu with the file Services and Automator Quick Actions that installed apps and your own workflows offer for the selection (compare tools, terminals, archivers…), including ones Apple limits to Finder, since Arbor stands in for Finder. Services turned off in System Settings › Keyboard › Keyboard Shortcuts › Services are hidden, and newly installed ones appear within 30 seconds. Finder extensions (such as Dropbox or OneDrive menus) only run inside Finder, so they can't appear. Choose the menu layout in Folder Options › View: a full menu with Services grouped (default), a full menu with Services listed one by one, or Windows 11's short menu with **Show more options**. `⌥`-right-click or `⇧F10` always opens the full menu.
- **Inline & batch rename** — `F2` or slow second click selects only the base name. Select multiple items and rename one to generate `Holiday (1).jpg`, `Holiday (2).jpg`… Warns before changing a visible extension.
- **Smart `New ▸` menu** — Always-available Text, Markdown, Rich Text, Shell Script, and ZIP Archive templates, plus auto-detected Word, Excel, PowerPoint, LibreOffice, and WPS templates shown only when installed, and custom user templates in `~/Library/Application Support/Arbor/Templates/`.
- **Built-in 7z, ZIP & TAR archive manager** — Double-click `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz`, or `.tar` archives to browse inside as folders with Spacebar Quick Look and single-entry extraction. Compress with quick formats or a 7-Zip–style **Add to Archive…** dialog (compression level, LZMA2/PPMd, solid archives, split volumes, metadata exclusion, and password protection — AES-256 when 7-Zip is installed).
- **Open with for files and folders** — Right-click any file, folder, mix of both, or the empty space in a folder for **Open with ▸**. It lists the apps that tell macOS they can open every selected item, with the macOS default first for files. **Choose another app…** opens a picker listing every installed app under Pinned, Suggested and Other apps, with search. The app you open from it is pinned to the top of Open with for that file type (folders have their own list) until you unpin it, and any app can be hidden from the list. For files of one type, the picker can also make an app the macOS default (**Always use this app to open .ext files**) and **Remove default** again, switching back to the app macOS used before Arbor changed it. Properties shows **Opens with … Change…**, which opens the same picker. Arbor has no built-in knowledge of any app, so a newly installed editor or IDE appears as soon as macOS knows about it.
- **Finder Tags & Multi-Tab Properties** — Assign macOS color tags (`Red`…`Gray` or custom tags) from the right-click **Tags ▸** menu, view color dots across all layouts, and filter with `tag:` in search. **Properties** (`⌥Return` / `⌘I`) features a full-width editable filename field, **General**, **Details** (EXIF + on-demand SHA-256/MD5 checksums), and live POSIX **Permissions**.
- **Safe delete, Trash & full Undo/Redo** — `Delete` / `⌘⌫` moves to Trash; `⇧Delete` / `⌥⌘⌫` deletes permanently after confirmation; `⇧⌘⌫` empties Trash. App-wide `⌘Z` / `⇧⌘Z` undoes and redoes copy, move, rename, delete, new folder/file, and compress operations.

### Network, Hotkey & Folder Options
- **Network shares** — Connect to Server (`⌘K`) and Map network drive for SMB, NFS, WebDAV, and FTP (`\\server\share` or `smb://server/share`), with optional reconnect at launch.
- **Open from anywhere** — Optional global hotkey (e.g. `⌥⌘E`, like `Win+E`) and *Open at login*.
- **Folder Options (`⌘,`)** — Explorer's 3-tab dialog (*General*, *View*, *Search*) with OK / Cancel / Apply and Restore Defaults: start location, single-click to open (with hover underline), item check boxes, compact view, hide extensions for known file types, hidden & protected OS files, restore previous windows at launch, Backspace behavior, type-into-search, and more.
- **Windows-style window buttons (optional)** — Folder Options › View can swap the traffic lights for Windows 11's Minimize, Maximize / Restore Down and Close buttons at the right of the title bar, with the red Close on hover. Off by default.
- **First-launch welcome** — One page lets you pick Mac or Windows window buttons, the full or short right-click menu, and whether file name extensions show, with **Use Arbor instead of Finder** and **Open Arbor at login** as extras. Help › **Show Welcome Again** brings it back.
- **Use Arbor instead of Finder** — Folder Options › General › **Make Arbor the Default** sends other apps' **Show in Finder** and reveal commands (from editors, browsers' downloads and so on) to Arbor, and asks macOS to open folders with Arbor too. Recent macOS versions keep Finder for folders opened from the Desktop, the Dock and some apps, and the dialog shows what took effect. **Restore Finder** undoes it. (Not available in the App Store edition.)

---

## Keyboard Shortcuts

Explorer shortcuts work alongside standard Mac shortcuts (on a Mac keyboard, Alt is `⌥`):

| Action | Explorer | Mac |
| --- | --- | --- |
| Open selected item | `Enter` | `⌘↓` |
| Open folder in new tab | Middle-click | |
| Open folder in its top pinned app (Open with) | | `⌥`-double-click |
| Back / Forward | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Up one level | `⌥↑` | `⌘↑` |
| Rename | `F2` | |
| Cut / Copy / Paste | | `⌘X` / `⌘C` / `⌘V` |
| Cancel pending Cut | `Esc` | `Esc` |
| Copy as path | | `⌥⌘C` |
| Undo / Redo | | `⌘Z` / `⇧⌘Z` |
| Delete to Trash | `Delete (⌦)` | `⌘⌫` |
| Delete permanently | `⇧Delete` | `⌥⌘⌫` |
| Empty Trash | | `⇧⌘⌫` |
| New folder / New text file | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Edit address bar | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Search | `F3` | `⌘F` |
| Refresh | `F5` | `⌘R` |
| Properties | `⌥Enter` | `⌘I` |
| Full right-click menu | `⇧F10` | `⌥`-right-click |
| Preview pane | `⌥P` | `⌥⌘P` |
| Details pane | `⌥⇧P` | `⇧⌥⌘P` |
| Dual-Pane / switch pane focus | `F6` | `⌥⌘2` |
| Quick Look | | `Space`, `⌘Y` |
| Switch layout (1…8) / zoom | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Connect to Server | | `⌘K` |
| First / Last item | `Home` / `End` | |
| New / reopen / duplicate / close tab | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| This Mac / Home / Hidden items | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Editions

Arbor builds two editions from the same codebase:

| | Direct Download (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distribution** | GitHub Releases (notarized), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (free) · [TestFlight beta](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | No (uses standard macOS folder permissions / Full Disk Access) | Yes (asks the first time you open a folder and keeps that access in a security-scoped bookmark) |
| **Updates** | Sparkle automatic updates | App Store |
| **Set as default folder viewer** | Yes | No (sandbox restriction) |

---

## Building from Source

**Requirements:** macOS 14+, Xcode 16+, and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Launch at a specific folder or language:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Architecture

```text
Arbor/
  App/            AppDelegate (windows, tabs, key monitor), MainMenu, BrowserWindowController
  Core/           Pure, unit-tested model: FileItem, Location, NavigationHistory, ViewSettings
                  & FileGrouping, NameGenerator, Format, PathResolver, Preferences
  Services/       DirectoryLoader, async DirectoryWatcher, Spotlight SearchService, VolumeService,
                  IconCache, ThumbnailProvider, FileClipboard, FileOperations, TransferPlanner,
                  NetworkLocations, GlobalHotKey, Distribution (Edition, SandboxAccess, Sparkle)
  UI/
    Browser/      BrowserViewController (+Commands, +Menus, +Delegates) — single command path
    AddressBar/   Breadcrumbs, path editing with autocomplete, search box
    CommandBar/   Command bar and status bar
    NavigationPane/ Lazy folder tree with auto-reveal and drag-and-drop
    Content/      ItemPresenter protocol, DetailsViewController, IconGridViewController (7 layouts),
                  ThisMacViewController, PreviewPaneController, DetailsPaneController
    Panels/       Properties, Folder Options, transfer progress
  Resources/      Assets, Info plists, 20 localizations (*.lproj)
ArborTests/       Unit tests for Core, Search, Grouping, Folder Merge, Network, and Clipboard
```

---

## License

Arbor is open-source software released under the [MIT License](LICENSE).
