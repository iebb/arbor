<div align="center">

# Arbor

**为 macOS 原生打造的 Windows 文件资源管理器体验。**

[English](../../README.md) · **简体中文** · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

真正的剪切与粘贴（`⌘X` / `⌘V`）· `Enter` 打开 · `F2` 重命名 · 可直接输入的地址栏 · 内置 7z/ZIP/TAR 管理器 · 双栏视图 · 废纸篓与 Finder 标签 · 20 种语言 · 原生 AppKit 速度

<br/>

**[下载最新版本](https://github.com/iebb/arbor/releases/latest)** · **[官方网站](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[TestFlight 公开测试版](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Arbor 详细信息视图与详细信息窗格](../screenshots/details-zh.png)

</div>

---

## 为什么选择 Arbor？

从 Windows 换到 macOS，往往意味着要重新适应用了几十年的文件管理习惯。**Arbor** 把完整的 Windows 11 文件资源管理器工作流带到 Mac 上——它使用 **Swift 和 AppKit** 从零编写（没有 Electron，也没有网页视图），因此始终快速、轻量、原生，并支持 macOS 标签页、快速查看、与 Finder 之间的拖放以及深色模式。

- **熟悉的操作习惯：** `⌘X` / `⌘V` 会真正剪切并移动文件（被剪切的项目会变暗，按 `Esc` 取消），`Enter` 打开，`F2` 重命名（只选中文件名主体），`Backspace` 返回上一级。
- **完整的文件资源管理器布局：** 左侧文件夹树、可点击的路径导航栏（支持直接输入路径以及 `cmd`/`zsh`）、可选的窗口内菜单栏、双栏视图（`⌥⌘2`）、8 种图标/列表/详细信息/内容布局、可折叠分组、预览窗格与详细信息窗格，以及状态栏。
- **内置压缩包与实用工具：** 压缩和解压 `.7z`、`.zip`、`.tar.gz`、`.tar.bz2`、`.tar.xz` 和 `.tar`，提供 7-Zip 风格的**添加到压缩包**对话框；双击压缩包即可像文件夹一样浏览其中内容；动态的**新建 ▸** 菜单；以及多标签页的**属性**窗口（可编辑文件名、EXIF、SHA-256/MD5 校验和、POSIX 权限）。
- **20 种语言：** English、简体中文、繁體中文、日本語、한국어、Español、Français、Deutsch、Português (Brasil)、Italiano、Русский、Nederlands、Polski、Türkçe、Українська、Tiếng Việt、ไทย、Bahasa Indonesia、Svenska 和 العربية——可在设置中切换，用词与 Windows 11 文件资源管理器保持一致。

---

## 截图

| 大图标与详细信息窗格（深色模式） | 文件夹选项（设置） |
| :---: | :---: |
| ![Arbor 深色模式照片](../screenshots/photos-dark-zh.png) | ![Arbor 文件夹选项](../screenshots/settings-zh.png) |

| 可折叠分组 | 属性对话框 |
| :---: | :---: |
| ![Arbor 可折叠分组](../screenshots/grouped-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

<div align="center">

![Arbor 此 Mac 视图](../screenshots/thismac-zh.png)

</div>

---

## 功能

### 窗口与导航
- **原生 macOS 标签页与双栏视图** —— `⌘T`、标签栏上的 `+`、`⇧⌘T` 重新打开关闭的标签页、`⇧⌘D` 复制标签页、关闭其他标签页，或用**鼠标中键点击**任意文件夹；如果更喜欢单文件夹窗口，可以在设置中关闭标签页。用 `⌥⌘2` 将任意窗口左右分屏（`F6` 切换焦点），也可以启用标题栏下方经典的**窗口内菜单栏**。
- **可直接输入的路径导航地址栏** —— 后退、前进、上移和刷新按钮；可点击的路径段并带有子文件夹下拉菜单；自动出现的 `«` 溢出菜单；右键点按后退/前进可查看历史记录。点击空白处（或按 `⌘L` / `⌥D` / `F4`）即可输入路径，并有内联文件夹自动补全（`~`、相对路径、带引号的路径、`This Mac`、`Trash`、`\\server\share`、`smb://…`），也可以输入 `cmd` / `zsh` 在当前文件夹打开终端。
- **基于 Spotlight 的搜索与筛选** —— 输入时即使用 Spotlight（`MDQuery`）搜索当前文件夹及其子文件夹；对于未建立索引的宗卷、隐藏的项目和 ZIP 压缩包，会自动回退到文件系统搜索。支持通配符（`*.pdf`、`IMG_????.jpg`）和筛选语法（`kind:image`、`ext:pdf`、`tag:Red`、`size:>10MB`、`modified:week`）。
- **导航窗格与废纸篓** —— 主目录、iCloud 云盘、固定到快速访问的文件夹、常用文件夹、此 Mac › 驱动器 › 文件夹，以及**废纸篓**（浏览已删除的项目、**放回原处**、拖放到废纸篓，以及**清倒废纸篓…**）。
- **命令栏与状态栏** —— `New ▾` · 剪切 · 复制 · 粘贴 · 重命名 · 共享 · 删除 · `Sort ▾` · `View ▾` · `⋯` · 预览 · 详细信息，并实时显示项目数、所选项目数量/大小，以及详细信息/大图标快速切换按钮。

### 视图与窗格
- **全部 8 种文件资源管理器布局**（`⌃⇧1`…`8`，用 `⌘+` / `⌘−` 平滑缩放）—— 超大图标、大图标、中等图标、小图标、列表、**详细信息**、平铺和**内容**。每个文件夹都会记住自己的布局、排序方式和分组。
- **详细信息视图与空白区域交互** —— 名称（带原生 **Finder 标签颜色圆点**）、修改日期、类型、大小（与文件资源管理器一样以 KB 显示）、标签、创建日期和文件夹（在搜索结果中）。自然排序（`file2` 排在 `file10` 之前）、文件夹优先、显示/隐藏列、拖动调整列顺序，以及*将所有列调整为合适大小*。在最后一列之后单击、右键点按或拖动框选，都会被视为文件夹的空白区域，与 Windows 文件资源管理器完全一致。
- **可折叠分组** —— 按名称、修改日期（*今天*、*昨天*、*上周*…）、类型或大小（*极小*、*小*、*中*…）分组。单击任意分组标题即可折叠/展开，右键点按可全部折叠/展开。
- **预览窗格（`⌥P`）与详细信息窗格（`⌥⇧P`）** —— 快速查看预览窗格，或 Windows 11 风格的详细信息窗格，显示大缩略图、文件类型、精确字节大小、实时计算的文件夹大小与项目数、Finder 标签、图像/视频尺寸、音频/视频时长、PDF 页数、日期和位置。
- **此 Mac** —— 一览用户文件夹、带圆角容量条的已装载驱动器、已映射的网络位置和收藏夹。

### 文件操作与压缩包
- **真正的剪切、复制和粘贴** —— 通过系统剪贴板与 Finder 互通；被剪切的项目在粘贴前会变暗（按 `Esc` 取消）。支持**粘贴替身**，在原位置粘贴时按 `name - Copy.ext` 的方式命名。
- **智能冲突处理与文件夹合并** —— 替换、跳过或保留两者，并可*为所有当前项目执行此操作*。已存在的文件夹可以合并（只在顶层询问一次；嵌套文件夹会静默合并，只有文件冲突时才会提示）。
- **拖放** —— 同一宗卷内为移动，不同宗卷之间为复制；按住 `⌥` 复制，按住 `⌘` 移动。可在 Arbor 内部、标签页/窗格之间、侧边栏中的废纸篓上以及与 Finder 之间使用。
- **来自已安装应用的服务** —— 右键菜单中有**服务 ▸** 子菜单，列出已安装应用和你自己的工作流为所选项目提供的文件服务和 Automator 快速操作（比较工具、终端、压缩工具…），其中也包括 Apple 限定只在 Finder 中出现的服务，因为 Arbor 可以替代 Finder。在“系统设置 › 键盘 › 键盘快捷键 › 服务”中关闭的服务会被隐藏，新安装的服务会在 30 秒内出现。Finder 扩展（例如 Dropbox 或 OneDrive 的菜单）只能在 Finder 内运行，因此不会出现。可以在“文件夹选项 › 查看”中选择菜单布局：将服务分组显示的完整菜单（默认）、逐项列出服务的完整菜单，或 Windows 11 带有**显示更多选项**的精简菜单。按住 `⌥` 右键点按或按 `⇧F10` 始终会打开完整菜单。
- **内联重命名与批量重命名** —— 按 `F2` 或缓慢地再次单击时只选中文件名主体。选择多个项目后重命名其中一个，即可生成 `Holiday (1).jpg`、`Holiday (2).jpg`…。更改可见的扩展名前会给出警告。
- **智能的 `New ▸` 菜单** —— 始终提供文本、Markdown、富文本、Shell 脚本和 ZIP 压缩包模板；自动检测 Word、Excel、PowerPoint、LibreOffice 和 WPS 模板，仅在已安装时显示；还支持放在 `~/Library/Application Support/Arbor/Templates/` 中的自定义模板。
- **内置 7z、ZIP 和 TAR 压缩包管理器** —— 双击 `.zip`、`.7z`、`.tar.gz`、`.tar.bz2`、`.tar.xz` 或 `.tar` 压缩包，即可像文件夹一样浏览其中内容，支持空格键快速查看和单个条目解压。可以使用快速格式压缩，也可以使用 7-Zip 风格的**添加到压缩包…**对话框（压缩级别、LZMA2/PPMd、固实压缩、分卷、排除元数据以及密码保护——安装 7-Zip 后使用 AES-256）。
- **文件和文件夹的“打开方式”** —— 右键点按任意文件、文件夹、两者的混合选择或文件夹中的空白处，即可使用**打开方式 ▸**。它会列出向 macOS 声明能打开所有所选项目的应用，对于文件，macOS 默认应用排在最前。**选择其他应用…** 会打开一个选择器，在“已固定”“建议”和“其他应用”下列出所有已安装的应用，并支持搜索。从选择器中打开的应用会被固定到该文件类型“打开方式”列表的顶部（文件夹有自己的列表），直到你取消固定；任何应用都可以从列表中隐藏。对于同一类型的文件，选择器还能将某个应用设为 macOS 默认应用（**始终使用此应用打开 .ext 文件**），也可以**移除默认**，切换回 Arbor 更改之前 macOS 使用的应用。属性窗口会显示**打开方式 … 更改…**，点击后打开同一个选择器。Arbor 不内置任何关于特定应用的知识，因此新安装的编辑器或 IDE 只要被 macOS 识别，就会立即出现。
- **Finder 标签与多标签页属性** —— 从右键**标签 ▸** 菜单为项目分配 macOS 颜色标签（`Red`…`Gray` 或自定义标签），在所有布局中显示颜色圆点，并可在搜索中用 `tag:` 筛选。**属性**（`⌥Return` / `⌘I`）提供全宽可编辑的文件名字段，以及**常规**、**详细信息**（EXIF + 按需计算的 SHA-256/MD5 校验和）和实时的 POSIX **权限**标签页。
- **安全删除、废纸篓与完整的撤销/重做** —— `Delete` / `⌘⌫` 移到废纸篓；`⇧Delete` / `⌥⌘⌫` 在确认后永久删除；`⇧⌘⌫` 清倒废纸篓。全局的 `⌘Z` / `⇧⌘Z` 可撤销和重做复制、移动、重命名、删除、新建文件夹/文件以及压缩操作。

### 网络、快捷键与文件夹选项
- **网络共享** —— 连接服务器（`⌘K`）和映射网络驱动器，支持 SMB、NFS、WebDAV 和 FTP（`\\server\share` 或 `smb://server/share`），并可选择在启动时重新连接。
- **随处打开** —— 可选的全局快捷键（例如 `⌥⌘E`，类似 `Win+E`）以及*登录时打开 Arbor*。
- **文件夹选项（`⌘,`）** —— 与文件资源管理器相同的 3 个标签页对话框（*常规*、*查看*、*搜索*），带有确定 / 取消 / 应用和还原默认值：启动位置、通过单击打开（悬停时显示下划线）、项目复选框、紧凑视图、隐藏已知文件类型的扩展名、隐藏文件与受保护的操作系统文件、启动时还原上一个文件夹窗口、Backspace 键行为、键入即搜索等。
- **Windows 样式的窗口按钮（可选）** —— 在“文件夹选项 › 查看”中，可以把红绿灯按钮换成 Windows 11 的最小化、最大化 / 向下还原和关闭按钮，位于标题栏右侧，悬停时关闭按钮显示为红色。默认关闭。
- **首次启动欢迎页面** — 在一个页面上选择 Mac 或 Windows 样式的窗口按钮、完整或简短的右键菜单，以及是否显示文件扩展名，还可开启**使用 Arbor 代替访达**和**登录时打开 Arbor**。可通过“帮助 › **再次显示欢迎页面**”重新打开。
- **用 Arbor 代替 Finder** —— “文件夹选项 › 常规”中的**将 Arbor 设为默认**会把其他应用中的**在访达中显示**及类似的定位命令（来自编辑器、浏览器的下载列表等）交给 Arbor 处理，并请求 macOS 也用 Arbor 打开文件夹。较新的 macOS 版本在从桌面、程序坞和部分应用中打开文件夹时仍会使用 Finder，对话框会显示实际生效的内容。**恢复访达**可撤销此设置。（App Store 版本不提供此功能。）

---

## 键盘快捷键

文件资源管理器的快捷键可与标准 Mac 快捷键同时使用（在 Mac 键盘上，Alt 即 `⌥`）：

| 操作 | 文件资源管理器 | Mac |
| --- | --- | --- |
| 打开所选项目 | `Enter` | `⌘↓` |
| 在新标签页中打开文件夹 | 鼠标中键点击 | |
| 用固定在最前的应用打开文件夹（打开方式） | | 按住 `⌥` 双击 |
| 后退 / 前进 | `⌥←` / `⌥→`、`Backspace` | `⌘[` / `⌘]` |
| 向上一级 | `⌥↑` | `⌘↑` |
| 重命名 | `F2` | |
| 剪切 / 复制 / 粘贴 | | `⌘X` / `⌘C` / `⌘V` |
| 取消待粘贴的剪切 | `Esc` | `Esc` |
| 复制文件地址 | | `⌥⌘C` |
| 撤销 / 重做 | | `⌘Z` / `⇧⌘Z` |
| 删除到废纸篓 | `Delete (⌦)` | `⌘⌫` |
| 永久删除 | `⇧Delete` | `⌥⌘⌫` |
| 清倒废纸篓 | | `⇧⌘⌫` |
| 新建文件夹 / 新建文本文件 | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| 编辑地址栏 | `⌥D`、`F4` | `⌘L`、`⇧⌘G` |
| 搜索 | `F3` | `⌘F` |
| 刷新 | `F5` | `⌘R` |
| 属性 | `⌥Enter` | `⌘I` |
| 完整右键菜单 | `⇧F10` | 按住 `⌥` 右键点按 |
| 预览窗格 | `⌥P` | `⌥⌘P` |
| 详细信息窗格 | `⌥⇧P` | `⇧⌥⌘P` |
| 双栏视图 / 切换窗格焦点 | `F6` | `⌥⌘2` |
| 快速查看 | | `Space`、`⌘Y` |
| 切换布局（1…8）/ 缩放 | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| 连接服务器 | | `⌘K` |
| 第一个 / 最后一个项目 | `Home` / `End` | |
| 新建 / 重新打开 / 复制 / 关闭标签页 | | `⌘T` / `⇧⌘T` / `⇧⌘D` / `⌘W` |
| 此 Mac / 主目录 / 隐藏的项目 | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## 版本

Arbor 从同一套代码构建出两个版本：

| | 直接下载版（`Arbor`） | Mac App Store 版（`Arbor Files`） |
| --- | --- | --- |
| **分发方式** | GitHub Releases（已公证）、Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)（免费） · [TestFlight 公开测试版](https://testflight.apple.com/join/hhZMEqaN) |
| **沙盒** | 否（使用标准的 macOS 文件夹权限 / 完全磁盘访问权限） | 是（通过安全范围书签一次性授予磁盘访问权限） |
| **更新** | Sparkle 自动更新 | App Store |
| **设为默认文件夹查看器** | 是 | 否（受沙盒限制） |

---

## 从源代码构建

**要求：** macOS 14+、Xcode 16+ 以及 [XcodeGen](https://github.com/yonaskolb/XcodeGen)（`brew install xcodegen`）。

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

以指定文件夹或语言启动：

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### 架构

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

## 许可证

Arbor 是基于 [MIT 许可证](../../LICENSE) 发布的开源软件。
