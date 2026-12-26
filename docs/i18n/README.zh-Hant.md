<div align="center">

# Arbor

**為 macOS 原生打造的 Windows 檔案總管體驗。**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · **繁體中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

真正的剪下與貼上（`⌘X` / `⌘V`）· `Enter` 開啟 · `F2` 重新命名 · 可直接輸入的網址列 · 內建 7z/ZIP/TAR 管理器 · 雙窗格檢視 · 垃圾桶與 Finder 標籤 · 20 種語言 · 原生 AppKit 速度

<br/>

**[下載最新版本](https://github.com/iebb/arbor/releases/latest)** · **[官方網站](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[TestFlight 公開測試版](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Arbor 詳細資料檢視與詳細資料窗格](../screenshots/details-zh.png)

</div>

---

## 為什麼選擇 Arbor？

從 Windows 換到 macOS，往往代表要重新適應用了數十年的檔案管理習慣。**Arbor** 將完整的 Windows 11 檔案總管工作流程帶到 Mac 上——它以 **Swift 與 AppKit** 從頭撰寫（沒有 Electron，也沒有網頁檢視），因此始終快速、輕巧且原生，並支援 macOS 標籤頁、快速查看、與 Finder 之間的拖放，以及深色模式。

- **熟悉的操作習慣：** `⌘X` / `⌘V` 會真正剪下並移動檔案（被剪下的項目會變暗，按 `Esc` 取消），`Enter` 開啟，`F2` 重新命名（只選取主檔名），`Backspace` 回到上一層。
- **完整的檔案總管版面配置：** 左側資料夾樹狀結構、可點選的階層式網址列（支援直接輸入路徑及 `cmd`/`zsh`）、可選的視窗內功能表列、雙窗格檢視（`⌥⌘2`）、8 種圖示/清單/詳細資料/內容版面配置、可摺疊的群組、預覽窗格與詳細資料窗格，以及狀態列。
- **內建封存檔與進階工具：** 壓縮與解壓縮 `.7z`、`.zip`、`.tar.gz`、`.tar.bz2`、`.tar.xz` 和 `.tar`，提供 7-Zip 風格的**加入封存檔**對話方塊；按兩下封存檔即可像資料夾一樣瀏覽其中內容；動態的**新增 ▸** 選單；以及多索引標籤的**內容**視窗（可編輯檔名、EXIF、SHA-256/MD5 總和檢查碼、POSIX 權限）。
- **20 種語言：** English、简体中文、繁體中文、日本語、한국어、Español、Français、Deutsch、Português (Brasil)、Italiano、Русский、Nederlands、Polski、Türkçe、Українська、Tiếng Việt、ไทย、Bahasa Indonesia、Svenska 和 العربية——可在設定中切換，用語與 Windows 11 檔案總管一致。

---

## 螢幕截圖

| 大圖示與詳細資料窗格（深色模式） | 資料夾選項（設定） |
| :---: | :---: |
| ![Arbor 深色模式相片](../screenshots/photos-dark-zh.png) | ![Arbor 資料夾選項](../screenshots/settings-zh.png) |

| 可摺疊的群組 | 內容對話方塊 |
| :---: | :---: |
| ![Arbor 可摺疊的群組](../screenshots/grouped-zh.png) | ![Arbor 內容](../screenshots/properties-zh.png) |

<div align="center">

![Arbor 此 Mac 檢視](../screenshots/thismac-zh.png)

</div>

---

## 功能

### 視窗與導覽
- **原生 macOS 標籤頁與雙窗格檢視** —— `⌘T`、標籤列上的 `+`、`⇧⌘T` 重新開啟已關閉的標籤頁、`⇧⌘D` 複製標籤頁、關閉其他標籤頁，或以**滑鼠中鍵按一下**任何資料夾；若偏好單一資料夾視窗，可在設定中關閉標籤頁。以 `⌥⌘2` 將任何視窗左右分割（`F6` 切換焦點），或啟用標題列下方經典的**視窗內功能表列**。
- **可直接輸入的階層式網址列** —— 上一頁、下一頁、向上一層與重新整理按鈕；可點選的路徑區段並附子資料夾下拉選單；自動出現的 `«` 溢位選單；在上一頁/下一頁按右鍵可檢視歷程記錄。按一下空白處（或按 `⌘L` / `⌥D` / `F4`）即可輸入路徑，並提供內嵌資料夾自動完成（`~`、相對路徑、加引號的路徑、`This Mac`、`Trash`、`\\server\share`、`smb://…`），也可輸入 `cmd` / `zsh` 在目前資料夾開啟終端機。
- **以 Spotlight 為基礎的搜尋與篩選** —— 在輸入的同時以 Spotlight（`MDQuery`）搜尋目前資料夾及其子資料夾；對於未建立索引的卷宗、隱藏的項目和 ZIP 封存檔，會自動改用檔案系統搜尋。支援萬用字元（`*.pdf`、`IMG_????.jpg`）與篩選語法（`kind:image`、`ext:pdf`、`tag:Red`、`size:>10MB`、`modified:week`）。
- **導覽窗格與垃圾桶** —— 家目錄、iCloud 雲碟、釘選到快速存取的資料夾、常用資料夾、此 Mac › 磁碟機 › 資料夾，以及**垃圾桶**（瀏覽已刪除的項目、**放回原處**、拖放至垃圾桶，以及**清空垃圾桶…**）。
- **命令列與狀態列** —— `New ▾` · 剪下 · 複製 · 貼上 · 重新命名 · 分享 · 刪除 · `Sort ▾` · `View ▾` · `⋯` · 預覽 · 詳細資料，並即時顯示項目數、選取數量/大小，以及詳細資料/大圖示快速切換按鈕。

### 檢視與窗格
- **全部 8 種檔案總管版面配置**（`⌃⇧1`…`8`，以 `⌘+` / `⌘−` 平滑縮放）—— 超大圖示、大圖示、中圖示、小圖示、清單、**詳細資料**、並排和**內容**。每個資料夾都會記住自己的版面配置、排序方式與群組方式。
- **詳細資料檢視與空白區域操作** —— 名稱（附原生 **Finder 標籤色點**）、修改日期、類型、大小（與檔案總管一樣以 KB 顯示）、標籤、建立日期和資料夾（於搜尋結果中）。自然排序（`file2` 排在 `file10` 之前）、資料夾優先、顯示/隱藏欄、拖曳調整欄順序，以及*自動調整所有欄大小*。在最後一欄之後按一下、按右鍵或拖曳框選，都會視為資料夾的空白區域，與 Windows 檔案總管完全相同。
- **可摺疊的群組** —— 依名稱、修改日期（*今天*、*昨天*、*上週*…）、類型或大小（*極小*、*小*、*中*…）分組。按一下任一群組標題即可摺疊/展開，按右鍵可全部摺疊/展開。
- **預覽窗格（`⌥P`）與詳細資料窗格（`⌥⇧P`）** —— 快速查看預覽窗格，或 Windows 11 風格的詳細資料窗格，顯示大型縮圖、檔案類型、精確位元組大小、即時計算的資料夾大小與項目數、Finder 標籤、影像/影片尺寸、音訊/影片長度、PDF 頁數、日期與位置。
- **此 Mac** —— 一覽使用者資料夾、附圓角容量列的已掛載磁碟機、已連線的網路位置與我的最愛。

### 檔案操作與封存檔
- **真正的剪下、複製與貼上** —— 透過系統剪貼簿與 Finder 互通；被剪下的項目在貼上前會變暗（按 `Esc` 取消）。支援**貼上替身**，在原位置貼上時以 `name - Copy.ext` 的方式命名。
- **智慧型衝突處理與資料夾合併** —— 取代、略過或兩者都保留，並可*對所有目前的項目執行此動作*。已存在的資料夾可以合併（只在最上層詢問一次；巢狀資料夾會直接合併，只有檔案衝突時才會詢問）。
- **拖放** —— 同一卷宗內為移動，不同卷宗之間為複製；按住 `⌥` 複製，按住 `⌘` 移動。可在 Arbor 內部、標籤頁/窗格之間、側邊欄中的垃圾桶上，以及與 Finder 之間使用。
- **來自已安裝應用程式的服務** —— 右鍵選單中有**服務 ▸** 子選單，列出已安裝的應用程式與你自己的工作流程為所選項目提供的檔案服務及 Automator 快速動作（比較工具、終端機、壓縮工具…），其中也包括 Apple 限定只在 Finder 中出現的服務，因為 Arbor 可以取代 Finder。在「系統設定 › 鍵盤 › 鍵盤快速鍵 › 服務」中關閉的服務會被隱藏，新安裝的服務會在 30 秒內出現。Finder 延伸功能（例如 Dropbox 或 OneDrive 的選單）只能在 Finder 中執行，因此不會出現。可在「資料夾選項 › 檢視」中選擇選單版面配置：將服務分組的完整選單（預設）、逐一列出服務的完整選單，或 Windows 11 附有**顯示更多選項**的精簡選單。按住 `⌥` 再按右鍵，或按 `⇧F10`，一律會開啟完整選單。
- **內嵌重新命名與批次重新命名** —— 按 `F2` 或緩慢地再按一下時，只會選取主檔名。選取多個項目後重新命名其中一個，即可產生 `Holiday (1).jpg`、`Holiday (2).jpg`…。變更可見的副檔名前會先提出警告。
- **智慧型 `New ▸` 選單** —— 隨時可用的文字、Markdown、RTF 格式文字、Shell 指令碼和 ZIP 封存檔範本；自動偵測 Word、Excel、PowerPoint、LibreOffice 與 WPS 範本，僅在已安裝時顯示；另支援放在 `~/Library/Application Support/Arbor/Templates/` 中的自訂範本。
- **內建 7z、ZIP 與 TAR 封存檔管理器** —— 按兩下 `.zip`、`.7z`、`.tar.gz`、`.tar.bz2`、`.tar.xz` 或 `.tar` 封存檔，即可像資料夾一樣瀏覽其中內容，支援空白鍵快速查看與單一項目解壓縮。可使用快速格式壓縮，或使用 7-Zip 風格的**加入封存檔…**對話方塊（壓縮等級、LZMA2/PPMd、固實壓縮、分割磁碟區、排除中繼資料，以及密碼保護——安裝 7-Zip 後使用 AES-256）。
- **檔案與資料夾的「開啟檔案」** —— 在任何檔案、資料夾、兩者混合的選取範圍，或資料夾中的空白處按右鍵，即可使用**開啟檔案 ▸**。它會列出向 macOS 表明能開啟所有所選項目的應用程式，檔案則以 macOS 預設應用程式排在最前面。**選擇其他應用程式…** 會開啟選擇器，在「已釘選」、「建議」與「其他應用程式」下列出所有已安裝的應用程式，並可搜尋。從選擇器開啟的應用程式，會被釘選到該檔案類型「開啟檔案」清單的頂端（資料夾有自己的清單），直到你取消釘選；任何應用程式都可以從清單中隱藏。對於同一類型的檔案，選擇器也能將某個應用程式設為 macOS 預設（**一律使用此應用程式開啟 .ext 檔案**），也可以**移除預設**，切換回 Arbor 變更之前 macOS 所使用的應用程式。內容視窗會顯示**開啟方式 … 變更…**，按下後會開啟同一個選擇器。Arbor 不內建任何特定應用程式的知識，因此新安裝的編輯器或 IDE 只要 macOS 認得，就會立即出現。
- **Finder 標籤與多索引標籤內容視窗** —— 從右鍵**標籤 ▸** 選單為項目指定 macOS 顏色標籤（`Red`…`Gray` 或自訂標籤），在所有版面配置中顯示色點，並可在搜尋中以 `tag:` 篩選。**內容**（`⌥Return` / `⌘I`）提供全寬可編輯的檔名欄位，以及**一般**、**詳細資料**（EXIF + 依需求計算的 SHA-256/MD5 總和檢查碼）與即時的 POSIX **權限**索引標籤。
- **安全刪除、垃圾桶與完整的復原/重做** —— `Delete` / `⌘⌫` 移至垃圾桶；`⇧Delete` / `⌥⌘⌫` 在確認後永久刪除；`⇧⌘⌫` 清空垃圾桶。整個 App 通用的 `⌘Z` / `⇧⌘Z` 可復原與重做複製、移動、重新命名、刪除、新增資料夾/檔案以及壓縮操作。

### 網路、快速鍵與資料夾選項
- **網路共用** —— 連線至伺服器（`⌘K`）與連線網路磁碟機，支援 SMB、NFS、WebDAV 與 FTP（`\\server\share` 或 `smb://server/share`），並可選擇在啟動時重新連線。
- **隨處開啟** —— 可選的全域快速鍵（例如 `⌥⌘E`，類似 `Win+E`）以及*登入時開啟 Arbor*。
- **資料夾選項（`⌘,`）** —— 與檔案總管相同的 3 個索引標籤對話方塊（*一般*、*檢視*、*搜尋*），附有確定 / 取消 / 套用與還原成預設值：起始位置、按一下開啟項目（指向時顯示底線）、項目核取方塊、精簡檢視、隱藏已知檔案類型的副檔名、隱藏檔案與受保護的作業系統檔案、啟動時還原先前的資料夾視窗、Backspace 鍵行為、輸入即搜尋等。
- **Windows 樣式的視窗按鈕（可選）** —— 在「資料夾選項 › 檢視」中，可將紅綠燈按鈕換成 Windows 11 的最小化、最大化 / 向下還原與關閉按鈕，位於標題列右側，滑鼠停留時關閉按鈕會顯示紅色。預設為關閉。
- **首次啟動歡迎頁面** — 在一個頁面上選擇 Mac 或 Windows 樣式的視窗按鈕、完整或簡短的右鍵選單，以及是否顯示副檔名，還可開啟**使用 Arbor 取代 Finder**和**登入時開啟 Arbor**。可透過「輔助說明 › **再次顯示歡迎頁面**」重新打開。
- **以 Arbor 取代 Finder** —— 「資料夾選項 › 一般」中的**將 Arbor 設為預設**，會把其他應用程式的**在 Finder 中顯示**及類似的顯示位置命令（來自編輯器、瀏覽器的下載清單等）交給 Arbor 處理，並要求 macOS 也以 Arbor 開啟資料夾。較新的 macOS 版本在從桌面、Dock 與部分應用程式開啟資料夾時仍會使用 Finder，對話方塊會顯示實際生效的項目。**恢復 Finder** 可還原此設定。（App Store 版本不提供此功能。）

---

## 鍵盤快速鍵

檔案總管的快速鍵可與標準 Mac 快速鍵同時使用（在 Mac 鍵盤上，Alt 即 `⌥`）：

| 動作 | 檔案總管 | Mac |
| --- | --- | --- |
| 開啟所選項目 | `Enter` | `⌘↓` |
| 在新標籤頁中開啟資料夾 | 滑鼠中鍵按一下 | |
| 以釘選在最上方的應用程式開啟資料夾（開啟檔案） | | 按住 `⌥` 按兩下 |
| 上一頁 / 下一頁 | `⌥←` / `⌥→`、`Backspace` | `⌘[` / `⌘]` |
| 向上一層 | `⌥↑` | `⌘↑` |
| 重新命名 | `F2` | |
| 剪下 / 複製 / 貼上 | | `⌘X` / `⌘C` / `⌘V` |
| 取消尚未貼上的剪下 | `Esc` | `Esc` |
| 複製路徑 | | `⌥⌘C` |
| 復原 / 重做 | | `⌘Z` / `⇧⌘Z` |
| 刪除至垃圾桶 | `Delete (⌦)` | `⌘⌫` |
| 永久刪除 | `⇧Delete` | `⌥⌘⌫` |
| 清空垃圾桶 | | `⇧⌘⌫` |
| 新增資料夾 / 新增文字檔 | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| 編輯網址列 | `⌥D`、`F4` | `⌘L`、`⇧⌘G` |
| 搜尋 | `F3` | `⌘F` |
| 重新整理 | `F5` | `⌘R` |
| 內容 | `⌥Enter` | `⌘I` |
| 完整右鍵選單 | `⇧F10` | 按住 `⌥` 再按右鍵 |
| 預覽窗格 | `⌥P` | `⌥⌘P` |
| 詳細資料窗格 | `⌥⇧P` | `⇧⌥⌘P` |
| 雙窗格檢視 / 切換窗格焦點 | `F6` | `⌥⌘2` |
| 快速查看 | | `Space`、`⌘Y` |
| 切換版面配置（1…8）/ 縮放 | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| 連線至伺服器 | | `⌘K` |
| 第一個 / 最後一個項目 | `Home` / `End` | |
| 新增 / 重新開啟 / 複製 / 關閉標籤頁 | | `⌘T` / `⇧⌘T` / `⇧⌘D` / `⌘W` |
| 此 Mac / 家目錄 / 隱藏的項目 | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## 版本

Arbor 以同一套程式碼建置出兩個版本：

| | 直接下載版（`Arbor`） | Mac App Store 版（`Arbor Files`） |
| --- | --- | --- |
| **發行方式** | GitHub Releases（已公證）、Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)（免費） · [TestFlight 公開測試版](https://testflight.apple.com/join/hhZMEqaN) |
| **沙盒** | 否（使用標準的 macOS 資料夾權限 / 完整磁碟取用權限） | 是（透過安全範圍書籤一次性授予磁碟存取權） |
| **更新** | Sparkle 自動更新 | App Store |
| **設為預設資料夾檢視器** | 是 | 否（受沙盒限制） |

---

## 從原始碼建置

**需求：** macOS 14 以上、Xcode 16 以上，以及 [XcodeGen](https://github.com/yonaskolb/XcodeGen)（`brew install xcodegen`）。

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

以指定的資料夾或語言啟動：

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### 架構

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

## 授權條款

Arbor 是以 [MIT 授權條款](../../LICENSE) 發布的開放原始碼軟體。
