<div align="center">

# Arbor

**Pengalaman File Explorer Windows, dibangun secara native untuk macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · **Bahasa Indonesia** · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Potong & Tempel sungguhan (`⌘X` / `⌘V`) · `Enter` untuk membuka · `F2` untuk mengubah nama · Bilah alamat dengan input langsung · Pengelola 7z/ZIP/TAR bawaan · Mode Panel Ganda · Tong Sampah & Tag Finder · 20 bahasa · Kecepatan AppKit native

<br/>

**[Unduh Rilis Terbaru](https://github.com/iebb/arbor/releases/latest)** · **[Situs Web](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Beta Publik TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Tampilan Detail Arbor dengan Panel detail](../screenshots/details-en.png)

</div>

---

## Mengapa Arbor?

Beralih dari Windows ke macOS sering kali berarti mempelajari ulang kebiasaan mengelola file yang sudah terbentuk selama puluhan tahun. **Arbor** menghadirkan alur kerja File Explorer Windows 11 secara utuh ke Mac — ditulis dari nol dengan **Swift dan AppKit** (tanpa Electron, tanpa web view) sehingga tetap cepat, ringan, dan native, lengkap dengan tab macOS, Lihat Cepat, seret dan lepas dengan Finder, serta Mode Gelap.

- **Kebiasaan yang sudah akrab:** `⌘X` / `⌘V` benar-benar memotong dan memindahkan file (item yang dipotong tampak redup, dan `Esc` membatalkannya), `Enter` membuka, `F2` mengubah nama (hanya memilih nama dasar), dan `Backspace` kembali.
- **Tata letak Explorer lengkap:** Pohon folder di kiri, bilah breadcrumb yang dapat diklik dengan input jalur langsung & `cmd`/`zsh`, bilah menu di dalam jendela (opsional), mode Panel Ganda (`⌥⌘2`), 8 tata letak ikon/daftar/detail/konten, grup yang dapat diciutkan, Panel pratinjau & Panel detail, serta bilah status.
- **Arsip & alat canggih bawaan:** Kompres dan ekstrak `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz`, dan `.tar` dengan dialog **Tambahkan ke Arsip** bergaya 7-Zip, klik dua kali arsip untuk menjelajahi isinya seperti folder, menu **Baru ▸** yang dinamis, dan **Properti** multi-tab (nama file yang dapat diedit, EXIF, checksum SHA-256/MD5, izin POSIX).
- **20 bahasa:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska, dan العربية — dapat diganti di Pengaturan, dengan istilah asli File Explorer Windows 11.

---

## Tangkapan Layar

| Ikon Besar & Panel Detail (Mode Gelap) | Opsi Folder (Pengaturan) |
| :---: | :---: |
| ![Foto Arbor dalam Mode Gelap](../screenshots/photos-dark-en.png) | ![Opsi Folder Arbor](../screenshots/settings-en.png) |

| Grup yang Dapat Diciutkan | Dialog Properti |
| :---: | :---: |
| ![Grup yang dapat diciutkan di Arbor](../screenshots/grouped-en.png) | ![Properti Arbor](../screenshots/properties-en.png) |

<div align="center">

![Tampilan Mac Ini di Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Tangkapan Layar Bahasa Tionghoa Sederhana</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Fitur

### Jendela & Navigasi
- **Tab macOS native & mode Panel Ganda** — `⌘T`, tombol `+` di bilah tab, `⇧⌘T` Buka Kembali Tab yang Ditutup, Duplikat Tab, Tutup Tab Lainnya, atau **klik tengah** pada folder mana pun; matikan tab di Pengaturan jika Anda lebih suka satu folder per jendela. Bagi jendela mana pun menjadi dua berdampingan dengan `⌥⌘2` (`F6` memindahkan fokus), atau aktifkan **bilah menu di dalam jendela** klasik (opsional) di bawah bilah judul.
- **Bilah alamat breadcrumb dengan input langsung** — Tombol Kembali, Maju, Naik, dan Segarkan; segmen jalur yang dapat diklik dengan dropdown subfolder; menu luapan `«` otomatis; klik kanan Kembali/Maju untuk melihat riwayat. Klik ruang kosong (atau tekan `⌘L` / `⌥D` / `F4`) untuk mengetik jalur dengan pelengkapan otomatis folder (`~`, jalur relatif, jalur bertanda kutip, `This Mac`, `Trash`, `\\server\share`, `smb://…`), atau jalankan `cmd` / `zsh` untuk membuka Terminal di folder saat ini.
- **Pencarian & filter berbasis Spotlight** — Mencari di folder saat ini beserta subfoldernya sambil Anda mengetik menggunakan Spotlight (`MDQuery`), dengan fallback otomatis ke sistem file untuk volume yang tidak diindeks, item tersembunyi, dan arsip ZIP. Mendukung wildcard (`*.pdf`, `IMG_????.jpg`) dan sintaks filter (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Panel navigasi & Tong Sampah** — Beranda, iCloud Drive, folder Akses cepat yang disematkan, folder yang sering dibuka, Mac Ini › drive › folder, dan **Tong Sampah** (jelajahi item yang dihapus, **Kembalikan** ke folder asalnya, seret dan lepas ke Tong Sampah, dan **Kosongkan Tong Sampah…**).
- **Bilah perintah & bilah status** — `New ▾` · Potong · Salin · Tempel · Ubah nama · Bagikan · Hapus · `Sort ▾` · `View ▾` · `⋯` · Pratinjau · Detail, ditambah jumlah item secara langsung, jumlah/ukuran pilihan, serta tombol cepat Detail / Ikon besar.

### Tampilan & Panel
- **Kedelapan tata letak Explorer** (`⌃⇧1`…`8`, zoom halus dengan `⌘+` / `⌘−`) — Ikon ekstra besar, Ikon besar, Ikon sedang, dan Ikon kecil, Daftar, **Detail**, Ubin, dan **Konten**. Setiap folder mengingat tata letak, urutan, dan pengelompokannya sendiri.
- **Tampilan Detail & perilaku ruang kosong** — Nama (dengan **titik warna Tag Finder** native), Tanggal diubah, Jenis, Ukuran (dalam KB, seperti Explorer), Tag, Tanggal dibuat, dan Folder (di hasil pencarian). Pengurutan alami (`file2` sebelum `file10`), folder dikelompokkan di atas, kolom dapat ditampilkan/disembunyikan, diurutkan ulang dengan diseret, dan *Sesuaikan Ukuran Semua Kolom*. Mengeklik, mengeklik kanan, atau menyeret kotak seleksi melewati kolom terakhir diperlakukan sebagai ruang kosong folder, persis seperti di Windows Explorer.
- **Grup yang dapat diciutkan** — Kelompokkan menurut Nama, Tanggal diubah (*Hari ini*, *Kemarin*, *Minggu lalu*…), Jenis, atau Ukuran (*Sangat kecil*, *Kecil*, *Sedang*…). Klik header grup untuk menciutkan/memperluas, atau klik kanan untuk menciutkan/memperluas semua grup.
- **Panel pratinjau (`⌥P`) & Panel detail (`⌥⇧P`)** — Panel pratinjau Lihat Cepat, atau Panel detail bergaya Windows 11 yang menampilkan gambar mini besar, jenis file, ukuran byte persis, ukuran folder & jumlah item secara langsung, tag Finder, dimensi gambar/video, durasi audio/video, jumlah halaman PDF, tanggal, dan lokasi.
- **Mac Ini** — Ringkasan cepat folder pengguna, drive yang terpasang dengan bilah kapasitas bersudut bulat, lokasi jaringan yang dipetakan, dan Favorit.

### Operasi File & Arsip
- **Potong, Salin & Tempel sungguhan** — Bekerja dengan Finder melalui clipboard sistem; item yang dipotong tampak redup sampai ditempel (tekan `Esc` untuk membatalkan). Mendukung **Tempel alias** dan penamaan `name - Copy.ext` saat menempel di folder yang sama.
- **Penanganan konflik cerdas & penggabungan folder** — Ganti, Lewati, atau Simpan Keduanya dengan *Lakukan ini untuk semua item saat ini*. Folder yang sudah ada dapat digabungkan (hanya bertanya sekali di tingkat teratas; folder bertingkat digabungkan tanpa bertanya dan hanya meminta konfirmasi untuk file yang bentrok).
- **Seret dan lepas** — Dalam volume yang sama dipindahkan, antarvolume disalin; tahan `⌥` untuk menyalin atau `⌘` untuk memindahkan. Berfungsi di dalam Arbor, antartab/antarpanel, ke Tong Sampah di bilah samping, dan dengan Finder.
- **Layanan dari aplikasi yang terpasang** — Menu klik kanan memiliki submenu **Layanan ▸** berisi Layanan file dan Tindakan Cepat Automator yang ditawarkan aplikasi terpasang dan alur kerja Anda sendiri untuk item yang dipilih (alat pembanding, terminal, pengarsip…), termasuk yang dibatasi Apple hanya untuk Finder, karena Arbor menggantikan peran Finder. Layanan yang dimatikan di Pengaturan Sistem › Papan Ketik › Pintasan Papan Ketik › Layanan disembunyikan, dan layanan yang baru dipasang muncul dalam 30 detik. Ekstensi Finder (seperti menu Dropbox atau OneDrive) hanya berjalan di dalam Finder, jadi tidak dapat muncul. Pilih tata letak menu di Opsi Folder › Tampilan: menu lengkap dengan Layanan dikelompokkan (bawaan), menu lengkap dengan Layanan dicantumkan satu per satu, atau menu singkat Windows 11 dengan **Tampilkan opsi lainnya**. `⌥`-klik kanan atau `⇧F10` selalu membuka menu lengkap.
- **Ubah nama langsung & massal** — `F2` atau klik kedua yang lambat hanya memilih nama dasar. Pilih beberapa item lalu ubah nama salah satunya untuk menghasilkan `Holiday (1).jpg`, `Holiday (2).jpg`… Memberi peringatan sebelum mengubah ekstensi yang terlihat.
- **Menu `New ▸` (Baru) yang cerdas** — Templat Teks, Markdown, Rich Text, Skrip Shell, dan Arsip ZIP yang selalu tersedia, ditambah templat Word, Excel, PowerPoint, LibreOffice, dan WPS yang terdeteksi otomatis dan hanya ditampilkan bila terpasang, serta templat kustom pengguna di `~/Library/Application Support/Arbor/Templates/`.
- **Pengelola arsip 7z, ZIP & TAR bawaan** — Klik dua kali arsip `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz`, atau `.tar` untuk menjelajahi isinya seperti folder, dengan Lihat Cepat lewat Spasi dan ekstraksi satu entri. Kompres dengan format cepat atau dialog **Tambahkan ke Arsip…** bergaya 7-Zip (tingkat kompresi, LZMA2/PPMd, arsip solid, volume terpisah, pengecualian metadata, dan perlindungan kata sandi — AES-256 bila 7-Zip terpasang).
- **Buka dengan untuk file dan folder** — Klik kanan file, folder, campuran keduanya, atau ruang kosong di folder untuk **Buka dengan ▸**. Menu ini mencantumkan aplikasi yang memberi tahu macOS bahwa mereka dapat membuka setiap item yang dipilih, dengan aplikasi bawaan macOS di urutan pertama untuk file. **Pilih aplikasi lain…** membuka pemilih yang mencantumkan setiap aplikasi terpasang di bawah Disematkan, Disarankan, dan Aplikasi lain, dilengkapi pencarian. Aplikasi yang Anda buka dari sana disematkan di bagian atas Buka dengan untuk jenis file tersebut (folder punya daftarnya sendiri) sampai Anda melepas sematannya, dan aplikasi apa pun dapat disembunyikan dari daftar. Untuk file dengan satu jenis, pemilih juga dapat menjadikan sebuah aplikasi sebagai bawaan macOS (**Selalu gunakan aplikasi ini untuk membuka file .ext**) lalu **Hapus default** lagi, yang mengembalikan ke aplikasi yang dipakai macOS sebelum Arbor mengubahnya. Properti menampilkan **Dibuka dengan … Ubah…**, yang membuka pemilih yang sama. Arbor tidak memiliki pengetahuan bawaan tentang aplikasi apa pun, jadi editor atau IDE yang baru dipasang akan muncul begitu macOS mengenalinya.
- **Tag Finder & Properti multi-tab** — Berikan tag warna macOS (`Red`…`Gray` atau tag kustom) dari menu klik kanan **Tag ▸**, lihat titik warna di semua tata letak, dan filter dengan `tag:` di pencarian. **Properti** (`⌥Return` / `⌘I`) memiliki kolom nama file selebar penuh yang dapat diedit, tab **Umum**, **Detail** (EXIF + checksum SHA-256/MD5 sesuai permintaan), dan **Izin** POSIX yang langsung diterapkan.
- **Penghapusan aman, Tong Sampah & Urungkan/Ulangi penuh** — `Delete` / `⌘⌫` memindahkan ke Tong Sampah; `⇧Delete` / `⌥⌘⌫` menghapus secara permanen setelah konfirmasi; `⇧⌘⌫` mengosongkan Tong Sampah. `⌘Z` / `⇧⌘Z` di seluruh aplikasi mengurungkan dan mengulangi operasi salin, pindah, ubah nama, hapus, folder/file baru, dan kompres.

### Jaringan, Tombol Pintas & Opsi Folder
- **Berbagi jaringan** — Hubungkan ke Server (`⌘K`) dan Petakan drive jaringan untuk SMB, NFS, WebDAV, dan FTP (`\\server\share` atau `smb://server/share`), dengan opsi menyambung ulang saat aplikasi dibuka.
- **Buka dari mana saja** — Tombol pintas global opsional (mis. `⌥⌘E`, seperti `Win+E`) dan *Buka Arbor saat masuk*.
- **Opsi Folder (`⌘,`)** — Dialog 3 tab ala Explorer (*Umum*, *Tampilan*, *Cari*) dengan OK / Batal / Terapkan dan Pulihkan Bawaan: lokasi awal, klik sekali untuk membuka (dengan garis bawah saat diarahkan), kotak centang item, tampilan ringkas, sembunyikan ekstensi untuk jenis file yang dikenal, file tersembunyi & file sistem operasi yang dilindungi, pulihkan jendela sebelumnya saat dibuka, perilaku Backspace, ketik untuk mencari, dan banyak lagi.
- **Tombol jendela gaya Windows (opsional)** — Opsi Folder › Tampilan dapat mengganti lampu lalu lintas dengan tombol Minimalkan, Maksimalkan / Pulihkan Ke Bawah, dan Tutup ala Windows 11 di sisi kanan bilah judul, dengan tombol Tutup berwarna merah saat diarahkan. Nonaktif secara bawaan.
- **Sambutan saat pertama dibuka** — Satu halaman untuk memilih tombol jendela gaya Mac atau Windows, menu klik kanan lengkap atau singkat, dan apakah ekstensi nama file ditampilkan, ditambah **Gunakan Arbor sebagai pengganti Finder** dan **Buka Arbor saat masuk**. Buka lagi lewat Bantuan › **Tampilkan Sambutan Lagi**.
- **Gunakan Arbor sebagai pengganti Finder** — Opsi Folder › Umum › **Jadikan Arbor Default** mengirim perintah **Tampilkan di Finder** dan perintah sejenis dari aplikasi lain (dari editor, unduhan browser, dan sebagainya) ke Arbor, serta meminta macOS membuka folder dengan Arbor juga. Versi macOS terbaru tetap memakai Finder untuk folder yang dibuka dari Desktop, Dock, dan beberapa aplikasi, dan dialog menampilkan apa saja yang berhasil diterapkan. **Pulihkan Finder** membatalkannya. (Tidak tersedia di edisi App Store.)

---

## Pintasan Papan Ketik

Pintasan Explorer berfungsi berdampingan dengan pintasan Mac standar (pada papan ketik Mac, Alt adalah `⌥`):

| Tindakan | Explorer | Mac |
| --- | --- | --- |
| Buka item yang dipilih | `Enter` | `⌘↓` |
| Buka folder di tab baru | Klik tengah | |
| Buka folder dengan aplikasi teratas yang disematkan (Buka dengan) | | `⌥`-klik dua kali |
| Kembali / Maju | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Naik satu tingkat | `⌥↑` | `⌘↑` |
| Ubah nama | `F2` | |
| Potong / Salin / Tempel | | `⌘X` / `⌘C` / `⌘V` |
| Batalkan Potong yang tertunda | `Esc` | `Esc` |
| Salin sebagai jalur | | `⌥⌘C` |
| Urungkan / Ulangi | | `⌘Z` / `⇧⌘Z` |
| Hapus ke Tong Sampah | `Delete (⌦)` | `⌘⌫` |
| Hapus secara permanen | `⇧Delete` | `⌥⌘⌫` |
| Kosongkan Tong Sampah | | `⇧⌘⌫` |
| Folder baru / File teks baru | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Edit bilah alamat | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Cari | `F3` | `⌘F` |
| Segarkan | `F5` | `⌘R` |
| Properti | `⌥Enter` | `⌘I` |
| Menu klik kanan lengkap | `⇧F10` | `⌥`-klik kanan |
| Panel pratinjau | `⌥P` | `⌥⌘P` |
| Panel detail | `⌥⇧P` | `⇧⌥⌘P` |
| Panel Ganda / pindahkan fokus panel | `F6` | `⌥⌘2` |
| Lihat Cepat | | `Space`, `⌘Y` |
| Ganti tata letak (1…8) / zoom | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Hubungkan ke Server | | `⌘K` |
| Item pertama / terakhir | `Home` / `End` | |
| Tab baru / buka kembali / duplikat / tutup | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Mac Ini / Beranda / Item tersembunyi | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Edisi

Arbor membangun dua edisi dari basis kode yang sama:

| | Unduhan Langsung (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distribusi** | GitHub Releases (dinotarisasi), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (gratis) · [Beta Publik TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | Tidak (menggunakan izin folder macOS standar / Akses Disk Penuh) | Ya (meminta izin saat folder pertama kali dibuka, lalu menyimpannya melalui bookmark security-scoped) |
| **Pembaruan** | Pembaruan otomatis Sparkle | App Store |
| **Jadikan penampil folder bawaan** | Ya | Tidak (batasan sandbox) |

---

## Membangun dari Kode Sumber

**Persyaratan:** macOS 14+, Xcode 16+, dan [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Jalankan di folder atau bahasa tertentu:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Arsitektur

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

## Lisensi

Arbor adalah perangkat lunak sumber terbuka yang dirilis di bawah [Lisensi MIT](../../LICENSE).
