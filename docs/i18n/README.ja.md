<div align="center">

# Arbor

**Windows のエクスプローラーの使い心地を、macOS ネイティブで。**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · **日本語** · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

本物の切り取りと貼り付け (`⌘X` / `⌘V`) · `Enter` で開く · `F2` で名前の変更 · 直接入力できるアドレス バー · 7z/ZIP/TAR マネージャー内蔵 · デュアル ペイン · ゴミ箱と Finder タグ · 20 言語 · ネイティブ AppKit の速さ

<br/>

**[最新リリースをダウンロード](https://github.com/iebb/arbor/releases/latest)** · **[Web サイト](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[TestFlight パブリック ベータ](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Arbor の詳細表示と詳細ウィンドウ](../screenshots/details-en.png)

</div>

---

## Arbor を選ぶ理由

Windows から macOS に乗り換えると、何十年も体に染みついたファイル操作の習慣を覚え直すことになりがちです。**Arbor** は Windows 11 のエクスプローラーのワークフローをまるごと Mac に持ち込みます。**Swift と AppKit** でゼロから書かれており (Electron も Web ビューも使っていません)、高速・軽量・ネイティブなまま、macOS のタブ、クイックルック、Finder とのドラッグ アンド ドロップ、ダークモードに対応しています。

- **慣れ親しんだ操作感:** `⌘X` / `⌘V` で本当にファイルを切り取って移動します (切り取った項目は薄く表示され、`Esc` で取り消し)。`Enter` で開き、`F2` で名前の変更 (拡張子を除いた部分だけを選択)、`Backspace` で戻ります。
- **エクスプローラーそのままのレイアウト:** 左側のフォルダー ツリー、パスの直接入力や `cmd`/`zsh` に対応したクリック可能なパンくずバー、オプションのウィンドウ内メニュー バー、デュアル ペイン (`⌥⌘2`)、アイコン/一覧/詳細/コンテンツの 8 種類のレイアウト、折りたためるグループ、プレビュー ウィンドウと詳細ウィンドウ、そしてステータス バー。
- **アーカイブとパワー ツールを内蔵:** `.7z`、`.zip`、`.tar.gz`、`.tar.bz2`、`.tar.xz`、`.tar` の圧縮と展開に対応し、7-Zip 風の**アーカイブに追加**ダイアログを備えています。アーカイブはダブルクリックするとフォルダーのように中身を参照でき、動的な**新規作成 ▸** メニューや、複数タブの**プロパティ** (ファイル名の編集、EXIF、SHA-256/MD5 チェックサム、POSIX アクセス権) も利用できます。
- **20 言語:** English、简体中文、繁體中文、日本語、한국어、Español、Français、Deutsch、Português (Brasil)、Italiano、Русский、Nederlands、Polski、Türkçe、Українська、Tiếng Việt、ไทย、Bahasa Indonesia、Svenska、العربية。設定から切り替えられ、Windows 11 のエクスプローラーと同じ用語を使っています。

---

## スクリーンショット

| 大アイコンと詳細ウィンドウ (ダークモード) | フォルダー オプション (設定) |
| :---: | :---: |
| ![Arbor のダークモードでの写真表示](../screenshots/photos-dark-en.png) | ![Arbor のフォルダー オプション](../screenshots/settings-en.png) |

| 折りたためるグループ | プロパティ ダイアログ |
| :---: | :---: |
| ![Arbor の折りたためるグループ](../screenshots/grouped-en.png) | ![Arbor のプロパティ](../screenshots/properties-en.png) |

<div align="center">

![Arbor の「この Mac」表示](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / 簡体字中国語のスクリーンショット</strong></summary>

<br/>

| 詳細表示と詳細ウィンドウ | ダークモードの大アイコン |
| :---: | :---: |
| ![Arbor 中国語版の詳細表示](../screenshots/details-zh.png) | ![Arbor 中国語版のダークモード](../screenshots/photos-dark-zh.png) |

| フォルダー オプション | ファイルのプロパティ |
| :---: | :---: |
| ![Arbor のフォルダー オプション (中国語)](../screenshots/settings-zh.png) | ![Arbor のプロパティ (中国語)](../screenshots/properties-zh.png) |

</details>

---

## 機能

### ウィンドウとナビゲーション
- **macOS ネイティブのタブとデュアル ペイン** — `⌘T`、タブ バーの `+`、`⇧⌘T` で閉じたタブを再度開く、`⇧⌘D` でタブを複製、他のタブを閉じる、またはフォルダーを**中クリック**。1 フォルダー 1 ウィンドウが好みなら、設定でタブをオフにできます。`⌥⌘2` でどのウィンドウも左右に分割でき (`F6` でフォーカスを切り替え)、タイトル バーの下にクラシックな**ウィンドウ内メニュー バー**を表示することもできます。
- **直接入力できるパンくず式アドレス バー** — 戻る、進む、上へ、最新の情報に更新の各ボタン。パスの各部分はクリックでき、サブフォルダーのドロップダウンも表示されます。入りきらない部分は自動的に `«` メニューにまとめられ、戻る/進むを右クリックすると履歴が表示されます。空いている部分をクリック (または `⌘L` / `⌥D` / `F4`) するとパスを入力でき、フォルダー名はその場で補完されます (`~`、相対パス、引用符付きのパス、`This Mac`、`Trash`、`\\server\share`、`smb://…`)。`cmd` / `zsh` と入力すれば、現在のフォルダーでターミナルを開きます。
- **Spotlight による検索とフィルター** — 入力に合わせて、現在のフォルダーとサブフォルダーを Spotlight (`MDQuery`) で検索します。インデックスのないボリューム、隠しファイル、ZIP アーカイブでは自動的にファイル システムの検索に切り替わります。ワイルドカード (`*.pdf`、`IMG_????.jpg`) とフィルター構文 (`kind:image`、`ext:pdf`、`tag:Red`、`size:>10MB`、`modified:week`) に対応しています。
- **ナビゲーション ウィンドウとゴミ箱** — ホーム、iCloud Drive、クイック アクセスにピン留めしたフォルダー、よく使うフォルダー、この Mac › ドライブ › フォルダー、そして**ゴミ箱** (削除した項目の参照、元のフォルダーに**戻す**、ゴミ箱へのドラッグ アンド ドロップ、**ゴミ箱を空にする…**)。
- **コマンド バーとステータス バー** — `New ▾` · 切り取り · コピー · 貼り付け · 名前の変更 · 共有 · 削除 · `Sort ▾` · `View ▾` · `⋯` · プレビュー · 詳細。さらに項目数、選択数とサイズをリアルタイムに表示し、詳細/大アイコンをすばやく切り替えられます。

### 表示とウィンドウ
- **エクスプローラーの 8 種類のレイアウトすべて** (`⌃⇧1`…`8`、`⌘+` / `⌘−` でなめらかにズーム) — 特大アイコン、大アイコン、中アイコン、小アイコン、一覧、**詳細**、並べて表示、**コンテンツ**。フォルダーごとにレイアウト、並べ替え、グループ化を記憶します。
- **詳細表示と空白部分の操作** — 名前 (ネイティブの **Finder タグの色の点**付き)、更新日時、種類、サイズ (エクスプローラーと同じく KB 単位)、タグ、作成日時、フォルダー (検索結果のみ)。自然順の並べ替え (`file2` が `file10` より前)、フォルダーを先頭に表示、列の表示/非表示、ドラッグでの列の並べ替え、*すべての列のサイズを自動的に変更する*に対応しています。最後の列より右側でのクリック、右クリック、範囲選択のドラッグは、Windows のエクスプローラーと同様にフォルダーの空白部分として扱われます。
- **折りたためるグループ** — 名前、更新日時 (*今日*、*昨日*、*先週*…)、種類、サイズ (*極小*、*小*、*中*…) でグループ化できます。グループの見出しをクリックすると折りたたみ/展開、右クリックですべてを折りたたみ/展開できます。
- **プレビュー ウィンドウ (`⌥P`) と詳細ウィンドウ (`⌥⇧P`)** — クイックルックによるプレビュー ウィンドウ、または Windows 11 風の詳細ウィンドウを表示します。詳細ウィンドウには大きなサムネイル、ファイルの種類、正確なバイト数、リアルタイムに計算されるフォルダーのサイズと項目数、Finder タグ、画像/動画の解像度、音声/動画の長さ、PDF のページ数、日付、場所が表示されます。
- **この Mac** — ユーザー フォルダー、角の丸い容量バー付きのマウント済みドライブ、割り当てたネットワークの場所、お気に入りをひと目で確認できます。

### ファイル操作とアーカイブ
- **本物の切り取り、コピー、貼り付け** — システムのクリップボードを通じて Finder とも連携します。切り取った項目は貼り付けるまで薄く表示されます (`Esc` で取り消し)。**エイリアスを貼り付け**に対応し、同じ場所に貼り付けると `name - Copy.ext` の形式で名前が付きます。
- **賢い競合処理とフォルダーの統合** — 置き換える、スキップ、両方とも残すを選べ、*現在の項目すべてに適用*することもできます。既存のフォルダーは統合できます (確認は最上位で 1 回だけ。入れ子のフォルダーは確認なしで統合され、ファイルが競合したときだけ確認します)。
- **ドラッグ アンド ドロップ** — 同じボリューム内では移動、別のボリュームへはコピー。`⌥` を押しながらでコピー、`⌘` を押しながらで移動します。Arbor 内、タブやペインの間、サイドバーのゴミ箱、Finder との間で使えます。
- **インストール済みアプリのサービス** — 右クリック メニューの**サービス ▸** サブメニューに、インストール済みのアプリや自作のワークフローが選択項目に対して提供するファイル サービスと Automator のクイックアクション (比較ツール、ターミナル、圧縮ツールなど) が表示されます。Arbor は Finder の代わりとして動作するため、Apple が Finder 専用にしているものも含まれます。「システム設定 › キーボード › キーボードショートカット › サービス」でオフにしたサービスは表示されず、新しくインストールしたサービスは 30 秒以内に表示されます。Finder 拡張機能 (Dropbox や OneDrive のメニューなど) は Finder の中でしか動作しないため表示されません。メニューのレイアウトは「フォルダー オプション › 表示」で選べます: サービスをまとめた完全なメニュー (既定)、サービスを 1 つずつ並べた完全なメニュー、または**その他のオプションを確認**を備えた Windows 11 の短いメニュー。`⌥` を押しながらの右クリックや `⇧F10` では、常に完全なメニューが開きます。
- **その場での名前の変更と一括変更** — `F2` または少し間を置いた 2 回目のクリックで、拡張子を除いた部分だけを選択します。複数の項目を選んで 1 つの名前を変更すると、`Holiday (1).jpg`、`Holiday (2).jpg`… のように連番が付きます。表示されている拡張子を変更する前には警告が出ます。
- **賢い `New ▸` メニュー** — テキスト、Markdown、リッチ テキスト、シェル スクリプト、ZIP アーカイブのテンプレートを常に用意。Word、Excel、PowerPoint、LibreOffice、WPS のテンプレートはインストールされている場合だけ自動的に表示され、`~/Library/Application Support/Arbor/Templates/` に置いた独自のテンプレートも使えます。
- **7z、ZIP、TAR アーカイブ マネージャー内蔵** — `.zip`、`.7z`、`.tar.gz`、`.tar.bz2`、`.tar.xz`、`.tar` のアーカイブをダブルクリックすると、フォルダーのように中身を参照でき、スペース キーでのクイックルックや個別の項目の展開も行えます。圧縮はクイック形式のほか、7-Zip 風の**アーカイブに追加…**ダイアログ (圧縮レベル、LZMA2/PPMd、ソリッド アーカイブ、分割ボリューム、メタデータの除外、パスワード保護 — 7-Zip がインストールされていれば AES-256) で行えます。
- **ファイルとフォルダーの「プログラムから開く」** — ファイル、フォルダー、その両方の組み合わせ、またはフォルダーの空白部分を右クリックすると**プログラムから開く ▸** が使えます。選択したすべての項目を開けると macOS に申告しているアプリが一覧表示され、ファイルの場合は macOS の既定のアプリが先頭に来ます。**別のアプリを選択…** を選ぶと、インストール済みのすべてのアプリを「ピン留め」「おすすめ」「その他のアプリ」に分けて表示する、検索可能なピッカーが開きます。ピッカーから開いたアプリは、そのファイルの種類の「プログラムから開く」の先頭にピン留めされ (フォルダーには専用の一覧があります)、ピン留めを外すまで残ります。どのアプリも一覧から非表示にできます。同じ種類のファイルについては、ピッカーからアプリを macOS の既定に設定 (**常にこのアプリを使って .ext ファイルを開く**) したり、**既定を解除**して Arbor が変更する前に macOS が使っていたアプリに戻したりもできます。プロパティには**プログラム … 変更…** が表示され、同じピッカーが開きます。Arbor は特定のアプリについての知識を一切持たないため、新しくインストールしたエディターや IDE も、macOS が認識した時点ですぐに表示されます。
- **Finder タグと複数タブのプロパティ** — 右クリックの**タグ ▸** メニューから macOS のカラー タグ (`Red`…`Gray` またはカスタム タグ) を付けられ、色の点はすべてのレイアウトに表示され、検索では `tag:` で絞り込めます。**プロパティ** (`⌥Return` / `⌘I`) には幅いっぱいの編集可能なファイル名欄と、**全般**、**詳細** (EXIF と必要に応じて計算する SHA-256/MD5 チェックサム)、リアルタイムに反映される POSIX **アクセス権**の各タブがあります。
- **安全な削除、ゴミ箱、完全な元に戻す/やり直し** — `Delete` / `⌘⌫` でゴミ箱に移動、`⇧Delete` / `⌥⌘⌫` で確認のうえ完全に削除、`⇧⌘⌫` でゴミ箱を空にします。アプリ全体で使える `⌘Z` / `⇧⌘Z` で、コピー、移動、名前の変更、削除、新しいフォルダー/ファイルの作成、圧縮を元に戻したりやり直したりできます。

### ネットワーク、ホットキー、フォルダー オプション
- **ネットワーク共有** — サーバーへ接続 (`⌘K`) とネットワーク ドライブの割り当てで SMB、NFS、WebDAV、FTP (`\\server\share` または `smb://server/share`) に対応し、起動時に再接続することもできます。
- **どこからでも開く** — オプションのグローバル ホットキー (例: `Win+E` のような `⌥⌘E`) と*ログイン時に Arbor を開く*。
- **フォルダー オプション (`⌘,`)** — エクスプローラーと同じ 3 タブのダイアログ (*全般*、*表示*、*検索*) で、OK / キャンセル / 適用と既定値に戻すを備えています: 開始位置、シングルクリックで開く (ポイント時に下線を表示)、項目チェック ボックス、コンパクト ビュー、登録されている拡張子は表示しない、隠しファイルと保護されたオペレーティング システム ファイル、起動時に以前のフォルダー ウィンドウを表示する、Backspace キーの動作、入力して検索、など。
- **Windows 形式のウィンドウ ボタン (オプション)** — 「フォルダー オプション › 表示」で、信号機ボタンを Windows 11 の最小化、最大化 / 元に戻す (縮小)、閉じるボタンに置き換え、タイトル バーの右側に表示できます。閉じるボタンはポイントすると赤くなります。既定ではオフです。
- **初回起動時のようこそ画面** — ウィンドウ ボタン (Mac 形式 / Windows 形式)、右クリック メニュー (完全 / 短い)、ファイル名拡張子の表示を 1 ページで選べます。**Finder の代わりに Arbor を使う**と**ログイン時に Arbor を開く**もここで設定できます。「ヘルプ › **ようこそ画面をもう一度表示**」でいつでも開けます。
- **Finder の代わりに Arbor を使う** — 「フォルダー オプション › 全般」の **Arbor を既定にする**を選ぶと、他のアプリの **Finder で表示**などの表示コマンド (エディターやブラウザーのダウンロード一覧など) が Arbor に送られ、macOS にもフォルダーを Arbor で開くよう依頼します。最近の macOS では、デスクトップや Dock、一部のアプリから開いたフォルダーは Finder のままとなり、実際に何が反映されたかはダイアログに表示されます。**Finder に戻す**で元に戻せます。(App Store 版では利用できません。)

---

## キーボード ショートカット

エクスプローラーのショートカットと標準の Mac のショートカットを併用できます (Mac のキーボードでは Alt は `⌥` です):

| 操作 | エクスプローラー | Mac |
| --- | --- | --- |
| 選択した項目を開く | `Enter` | `⌘↓` |
| フォルダーを新しいタブで開く | 中クリック | |
| ピン留めした先頭のアプリでフォルダーを開く (プログラムから開く) | | `⌥` + ダブルクリック |
| 戻る / 進む | `⌥←` / `⌥→`、`Backspace` | `⌘[` / `⌘]` |
| 1 つ上の階層へ | `⌥↑` | `⌘↑` |
| 名前の変更 | `F2` | |
| 切り取り / コピー / 貼り付け | | `⌘X` / `⌘C` / `⌘V` |
| 保留中の切り取りを取り消す | `Esc` | `Esc` |
| パスのコピー | | `⌥⌘C` |
| 元に戻す / やり直し | | `⌘Z` / `⇧⌘Z` |
| ゴミ箱に削除 | `Delete (⌦)` | `⌘⌫` |
| 完全に削除 | `⇧Delete` | `⌥⌘⌫` |
| ゴミ箱を空にする | | `⇧⌘⌫` |
| 新しいフォルダー / 新しいテキスト ファイル | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| アドレス バーを編集 | `⌥D`、`F4` | `⌘L`、`⇧⌘G` |
| 検索 | `F3` | `⌘F` |
| 最新の情報に更新 | `F5` | `⌘R` |
| プロパティ | `⌥Enter` | `⌘I` |
| 完全な右クリック メニュー | `⇧F10` | `⌥` + 右クリック |
| プレビュー ウィンドウ | `⌥P` | `⌥⌘P` |
| 詳細ウィンドウ | `⌥⇧P` | `⇧⌥⌘P` |
| デュアル ペイン / ペインのフォーカス切り替え | `F6` | `⌥⌘2` |
| クイックルック | | `Space`、`⌘Y` |
| レイアウトの切り替え (1…8) / ズーム | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| サーバーへ接続 | | `⌘K` |
| 最初 / 最後の項目 | `Home` / `End` | |
| 新しいタブ / 閉じたタブを再度開く / 複製 / 閉じる | | `⌘T` / `⇧⌘T` / `⇧⌘D` / `⌘W` |
| この Mac / ホーム / 隠しファイル | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## エディション

Arbor は同じコードベースから 2 つのエディションをビルドしています:

| | 直接ダウンロード版 (`Arbor`) | Mac App Store 版 (`Arbor Files`) |
| --- | --- | --- |
| **配布** | GitHub Releases (公証済み)、Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (無料) · [TestFlight パブリック ベータ](https://testflight.apple.com/join/hhZMEqaN) |
| **サンドボックス** | なし (macOS 標準のフォルダーのアクセス権 / フルディスクアクセスを使用) | あり (セキュリティスコープ付きブックマークで、ディスクへのアクセスを一度だけ許可) |
| **アップデート** | Sparkle による自動アップデート | App Store |
| **既定のフォルダー ビューアーに設定** | 可能 | 不可 (サンドボックスの制限) |

---

## ソースからのビルド

**必要なもの:** macOS 14 以降、Xcode 16 以降、[XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)。

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

特定のフォルダーや言語で起動するには:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### アーキテクチャ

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

## ライセンス

Arbor は [MIT ライセンス](../../LICENSE) の下で公開されているオープンソース ソフトウェアです。
