<div align="center">

# Arbor

**Windows Dosya Gezgini deneyimi, macOS için yerel olarak geliştirildi.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · **Türkçe** · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Gerçek Kes ve Yapıştır (`⌘X` / `⌘V`) · Açmak için `Enter` · Yeniden adlandırmak için `F2` · Doğrudan yazılabilen adres çubuğu · Yerleşik 7z/ZIP/TAR yöneticisi · Çift Bölme modu · Çöp Sepeti ve Finder Etiketleri · 20 dil · Yerel AppKit hızı

<br/>

**[En Son Sürümü İndir](https://github.com/iebb/arbor/releases/latest)** · **[Web Sitesi](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[TestFlight Genel Beta](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Ayrıntılar bölmesiyle Arbor Ayrıntılar görünümü](../screenshots/details-en.png)

</div>

---

## Neden Arbor?

Windows'tan macOS'e geçmek, çoğu zaman yıllar içinde oturmuş dosya yönetimi alışkanlıklarını yeniden öğrenmek anlamına gelir. **Arbor**, Windows 11 Dosya Gezgini'nin tüm iş akışını Mac'e taşır. Hızlı, hafif ve yerel kalması için **Swift ve AppKit** ile sıfırdan yazılmıştır (Electron yok, web görünümü yok); macOS sekmeleri, Quick Look, Finder ile sürükle-bırak ve Karanlık Mod ile tam uyumludur.

- **Tanıdık alışkanlıklar:** `⌘X` / `⌘V` dosyaları gerçekten keser ve taşır (kesilen öğeler soluk görünür, iptal için `Esc`), `Enter` açar, `F2` yeniden adlandırır (yalnızca temel adı seçer) ve `Backspace` geri gider.
- **Eksiksiz Gezgin düzeni:** Solda klasör ağacı, doğrudan yol girişi ve `cmd`/`zsh` desteğine sahip tıklanabilir içerik haritası çubuğu, isteğe bağlı pencere içi menü çubuğu, Çift Bölme modu (`⌥⌘2`), 8 simge/liste/ayrıntılar/içerik düzeni, daraltılabilir gruplar, Önizleme ve Ayrıntılar bölmeleri ve durum çubuğu.
- **Yerleşik arşivler ve güçlü araçlar:** 7-Zip tarzı **Arşive Ekle** iletişim kutusuyla `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` ve `.tar` dosyalarını sıkıştırın ve ayıklayın; arşivlere çift tıklayarak içlerinde klasör gibi gezinin; dinamik **Yeni ▸** menüsü ve çok sekmeli **Özellikler** (düzenlenebilir dosya adı, EXIF, SHA-256/MD5 sağlama toplamları, POSIX izinleri).
- **20 dil:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska ve العربية — Ayarlar'dan değiştirilebilir ve Windows 11 Dosya Gezgini'nin özgün terimlerini kullanır.

---

## Ekran Görüntüleri

| Büyük Simgeler ve Ayrıntılar Bölmesi (Karanlık Mod) | Klasör Seçenekleri (Ayarlar) |
| :---: | :---: |
| ![Arbor Karanlık Mod Fotoğraflar](../screenshots/photos-dark-en.png) | ![Arbor Klasör Seçenekleri](../screenshots/settings-en.png) |

| Daraltılabilir Gruplar | Özellikler İletişim Kutusu |
| :---: | :---: |
| ![Arbor Daraltılabilir Gruplar](../screenshots/grouped-en.png) | ![Arbor Özellikler](../screenshots/properties-en.png) |

<div align="center">

![Arbor Bu Mac görünümü](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Basitleştirilmiş Çince Ekran Görüntüleri</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Özellikler

### Pencere ve Gezinti
- **Yerel macOS sekmeleri ve Çift Bölme modu** — `⌘T`, sekme çubuğundaki `+`, `⇧⌘T` Kapatılan Sekmeyi Yeniden Aç, Sekmeyi Çoğalt, Diğer Sekmeleri Kapat veya herhangi bir klasöre **orta tıklama**; tek klasörlü pencereleri tercih ediyorsanız sekmeleri Ayarlar'dan kapatabilirsiniz. Herhangi bir pencereyi `⌥⌘2` ile yan yana bölün (`F6` odağı değiştirir) veya başlık çubuğunun altında isteğe bağlı klasik **pencere içi menü çubuğunu** etkinleştirin.
- **Doğrudan yazılabilen içerik haritası adres çubuğu** — Geri, İleri, Yukarı ve Yenile düğmeleri; alt klasör açılır menüleri olan tıklanabilir yol parçaları; otomatik `«` taşma menüsü; geçmiş için Geri/İleri'ye sağ tıklama. Boş alana tıklayarak (veya `⌘L` / `⌥D` / `F4` tuşlarına basarak) satır içi klasör otomatik tamamlamasıyla yol yazın (`~`, göreli yollar, tırnak içindeki yollar, `This Mac`, `Trash`, `\\server\share`, `smb://…`) ya da geçerli klasörde Terminal'i açmak için `cmd` / `zsh` çalıştırın.
- **Spotlight destekli arama ve filtreler** — Siz yazarken Spotlight (`MDQuery`) ile geçerli klasörü ve alt klasörlerini arar; dizine eklenmemiş birimler, gizli öğeler ve ZIP arşivleri için otomatik olarak dosya sistemi aramasına geçer. Joker karakterleri (`*.pdf`, `IMG_????.jpg`) ve filtre söz dizimini (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`) destekler.
- **Gezinti bölmesi ve Çöp Sepeti** — Giriş, iCloud Drive, sabitlenmiş Hızlı erişim klasörleri, sık kullanılan klasörler, Bu Mac › sürücüler › klasörler ve **Çöp Sepeti** (silinen öğelere göz atın, **Geri Koy** ile özgün klasöre geri taşıyın, sürükleyip bırakarak çöpe atın ve **Çöp Sepetini Boşalt…**).
- **Komut çubuğu ve durum çubuğu** — `Yeni ▾` · Kes · Kopyala · Yapıştır · Yeniden Adlandır · Paylaş · Sil · `Sırala ▾` · `Görünüm ▾` · `⋯` · Önizleme · Ayrıntılar; ayrıca canlı öğe sayısı, seçim sayısı/boyutu ve hızlı Ayrıntılar / Büyük simgeler geçişleri.

### Görünümler ve Bölmeler
- **Gezgin'in 8 düzeninin tamamı** (`⌃⇧1`…`8`, `⌘+` / `⌘−` ile akıcı yakınlaştırma) — Çok büyük, Büyük, Orta ve Küçük simgeler, Liste, **Ayrıntılar**, Döşemeler ve **İçerik**. Her klasör kendi düzenini, sıralama düzenini ve gruplandırmasını hatırlar.
- **Ayrıntılar görünümü ve boş alan davranışı** — Ad (yerel **Finder Etiketi renk noktalarıyla**), Değiştirme tarihi, Tür, Boyut (Gezgin'deki gibi KB cinsinden), Etiketler, Oluşturma tarihi ve Klasör (arama sonuçlarında). Doğal sıralama (`file2`, `file10`'dan önce), önce klasörler, sütun gösterme/gizleme, sürükleyerek yeniden sıralama ve *Tüm Sütunları Sığacak Şekilde Boyutlandır*. Son sütunun ötesine tıklamak, sağ tıklamak veya seçim çerçevesi sürüklemek, tıpkı Windows Gezgini'ndeki gibi klasörün boş alanı olarak işlem görür.
- **Daraltılabilir gruplar** — Ad, Değiştirme tarihi (*Bugün*, *Dün*, *Geçen hafta*…), Tür veya Boyut (*Çok küçük*, *Küçük*, *Orta*…) ölçütüne göre gruplandırın. Daraltmak/genişletmek için herhangi bir grup başlığına tıklayın veya tümünü daraltmak/genişletmek için sağ tıklayın.
- **Önizleme bölmesi (`⌥P`) ve Ayrıntılar bölmesi (`⌥⇧P`)** — Quick Look önizleme bölmesi veya büyük küçük resimleri, dosya türünü, bayt cinsinden tam boyutu, canlı klasör boyutunu ve öğe sayısını, Finder etiketlerini, görüntü/video boyutlarını, ses/video süresini, PDF sayfa sayısını, tarihleri ve konumu gösteren Windows 11 tarzı Ayrıntılar bölmesi.
- **Bu Mac** — Kullanıcı klasörlerine, yuvarlatılmış kapasite çubuklarıyla bağlı sürücülere, eşlenmiş ağ konumlarına ve Sık Kullanılanlar'a hızlı bir genel bakış.

### Dosya İşlemleri ve Arşivler
- **Gerçek Kes, Kopyala ve Yapıştır** — Sistem panosu üzerinden Finder ile birlikte çalışır; kesilen öğeler yapıştırılana kadar soluk görünür (iptal etmek için `Esc` tuşuna basın). **Kısayol yapıştır** desteği sunar ve aynı yere yapıştırırken `name - Copy.ext` adlandırmasını kullanır.
- **Akıllı çakışma yönetimi ve klasör birleştirme** — *Bunu tüm geçerli öğeler için yap* seçeneğiyle Değiştir, Atla veya Her İkisini de Tut. Var olan klasörler birleştirilebilir (yalnızca en üst düzeyde bir kez sorulur; iç içe klasörler sessizce birleşir ve yalnızca çakışan dosyalar için soru sorulur).
- **Sürükle ve bırak** — Aynı birimde taşır, farklı birimde kopyalar; kopyalamak için `⌥`, taşımak için `⌘` tuşunu basılı tutun. Arbor içinde, sekmeler/bölmeler arasında, kenar çubuğundaki Çöp Sepeti'ne ve Finder ile çalışır.
- **Yüklü uygulamalardan gelen Servisler** — Sağ tıklama menüsünde, yüklü uygulamaların ve kendi iş akışlarınızın seçim için sunduğu dosya Servislerini ve Automator Hızlı Eylemlerini (karşılaştırma araçları, terminaller, arşivleyiciler…) içeren bir **Servisler ▸** alt menüsü bulunur. Arbor, Finder'ın yerine geçtiği için Apple'ın yalnızca Finder ile sınırladığı servisler de buna dahildir. Sistem Ayarları › Klavye › Klavye Kısayolları › Servisler bölümünde kapatılan servisler gizlenir ve yeni yüklenenler 30 saniye içinde görünür. Finder uzantıları (Dropbox veya OneDrive menüleri gibi) yalnızca Finder içinde çalıştığından burada görünemez. Menü düzenini Klasör Seçenekleri › Görünüm bölümünden seçin: Servislerin gruplandığı tam menü (varsayılan), Servislerin tek tek listelendiği tam menü veya **Daha fazla seçenek göster** içeren Windows 11 kısa menüsü. `⌥` ile sağ tıklama veya `⇧F10` her zaman tam menüyü açar.
- **Satır içi ve toplu yeniden adlandırma** — `F2` veya yavaş ikinci tıklama yalnızca temel adı seçer. Birden çok öğe seçip birini yeniden adlandırarak `Holiday (1).jpg`, `Holiday (2).jpg`… adlarını oluşturun. Görünür bir uzantıyı değiştirmeden önce uyarır.
- **Akıllı `Yeni ▸` menüsü** — Her zaman kullanılabilen Metin, Markdown, Zengin Metin, Kabuk Betiği ve ZIP Arşivi şablonları; yalnızca yüklü olduklarında gösterilen, otomatik algılanan Word, Excel, PowerPoint, LibreOffice ve WPS şablonları ve `~/Library/Application Support/Arbor/Templates/` içindeki özel kullanıcı şablonları.
- **Yerleşik 7z, ZIP ve TAR arşiv yöneticisi** — `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz` veya `.tar` arşivlerine çift tıklayarak içlerinde klasör gibi gezinin; Boşluk tuşuyla Quick Look ve tek öğe ayıklama desteklenir. Hızlı biçimlerle veya 7-Zip tarzı **Arşive Ekle…** iletişim kutusuyla sıkıştırın (sıkıştırma düzeyi, LZMA2/PPMd, katı arşivler, bölünmüş birimler, meta veri hariç tutma ve parola koruması — 7-Zip yüklüyse AES-256).
- **Dosyalar ve klasörler için Birlikte aç** — Herhangi bir dosyaya, klasöre, ikisinin karışımına veya bir klasördeki boş alana sağ tıklayarak **Birlikte aç ▸** menüsüne ulaşın. Menü, macOS'e seçilen her öğeyi açabileceğini bildiren uygulamaları listeler; dosyalarda macOS varsayılanı en üstte yer alır. **Başka bir uygulama seç…**, yüklü tüm uygulamaları Sabitlenenler, Önerilenler ve Diğer uygulamalar başlıkları altında listeleyen, arama özellikli bir seçici açar. Buradan açtığınız uygulama, siz sabitlemeyi kaldırana kadar o dosya türü için Birlikte aç menüsünün en üstüne sabitlenir (klasörlerin kendi listesi vardır) ve herhangi bir uygulama listeden gizlenebilir. Tek türdeki dosyalar için seçici, bir uygulamayı macOS varsayılanı yapabilir (**.ext dosyalarını açmak için her zaman bu uygulamayı kullan**) ve **Varsayılanı kaldır** ile bunu geri alarak macOS'in Arbor değiştirmeden önce kullandığı uygulamaya dönebilir. Özellikler, aynı seçiciyi açan **Birlikte aç … Değiştir…** satırını gösterir. Arbor'da herhangi bir uygulamaya özel yerleşik bilgi yoktur; bu nedenle yeni yüklenen bir düzenleyici veya IDE, macOS onu tanır tanımaz görünür.
- **Finder Etiketleri ve Çok Sekmeli Özellikler** — Sağ tıklama **Etiketler ▸** menüsünden macOS renk etiketleri (`Red`…`Gray` veya özel etiketler) atayın, renk noktalarını tüm düzenlerde görün ve aramada `tag:` ile filtreleyin. **Özellikler** (`⌥Return` / `⌘I`); tam genişlikte düzenlenebilir dosya adı alanı, **Genel**, **Ayrıntılar** (EXIF + isteğe bağlı SHA-256/MD5 sağlama toplamları) ve canlı POSIX **İzinler** sekmelerini içerir.
- **Güvenli silme, Çöp Sepeti ve tam Geri Al/Yinele** — `Delete` / `⌘⌫` Çöp Sepeti'ne taşır; `⇧Delete` / `⌥⌘⌫` onaydan sonra kalıcı olarak siler; `⇧⌘⌫` Çöp Sepeti'ni boşaltır. Uygulama genelinde `⌘Z` / `⇧⌘Z`; kopyalama, taşıma, yeniden adlandırma, silme, yeni klasör/dosya ve sıkıştırma işlemlerini geri alır ve yineler.

### Ağ, Kısayol Tuşu ve Klasör Seçenekleri
- **Ağ paylaşımları** — SMB, NFS, WebDAV ve FTP için Sunucuya Bağlan (`⌘K`) ve Ağ sürücüsüne bağlan (`\\server\share` veya `smb://server/share`); isteğe bağlı olarak başlangıçta yeniden bağlanma.
- **Her yerden açın** — İsteğe bağlı genel kısayol tuşu (ör. `Win+E` gibi `⌥⌘E`) ve *Oturum açıldığında Arbor'ı aç*.
- **Klasör Seçenekleri (`⌘,`)** — Gezgin'in 3 sekmeli iletişim kutusu (*Genel*, *Görünüm*, *Ara*); Tamam / İptal / Uygula ve Varsayılanları Geri Yükle ile birlikte: başlangıç konumu, tek tıklamayla açma (üzerine gelindiğinde alt çizgiyle), öğe onay kutuları, kompakt görünüm, bilinen dosya türleri için uzantıları gizleme, gizli ve korunan işletim sistemi dosyaları, başlangıçta önceki pencereleri geri yükleme, Backspace davranışı, yazarak aramaya geçme ve daha fazlası.
- **Windows tarzı pencere düğmeleri (isteğe bağlı)** — Klasör Seçenekleri › Görünüm, trafik ışıklarını başlık çubuğunun sağındaki Windows 11 Simge durumuna küçült, Ekranı kapla / Aşağı geri getir ve Kapat düğmeleriyle değiştirebilir; Kapat, üzerine gelindiğinde kırmızı olur. Varsayılan olarak kapalıdır.
- **İlk açılışta karşılama** — Tek sayfada Mac veya Windows tarzı pencere düğmelerini, tam veya kısa sağ tıklama menüsünü ve dosya uzantılarının gösterilip gösterilmeyeceğini seçin; ayrıca **Finder yerine Arbor’ı kullan** ve **Oturum açıldığında Arbor'ı aç** seçenekleri vardır. Yardım › **Karşılama Sayfasını Yeniden Göster** ile geri getirilir.
- **Finder yerine Arbor'ı kullanın** — Klasör Seçenekleri › Genel › **Arbor’u Varsayılan Yap**, diğer uygulamaların **Finder'da Göster** ve gösterme komutlarını (düzenleyicilerden, tarayıcıların indirmelerinden vb.) Arbor'a yönlendirir ve macOS'ten klasörleri de Arbor ile açmasını ister. Yeni macOS sürümleri, Masaüstü'nden, Dock'tan ve bazı uygulamalardan açılan klasörler için Finder'ı kullanmaya devam eder; iletişim kutusu neyin etkili olduğunu gösterir. **Finder'ı Geri Yükle** bunu geri alır. (App Store sürümünde kullanılamaz.)

---

## Klavye Kısayolları

Gezgin kısayolları standart Mac kısayollarıyla birlikte çalışır (Mac klavyesinde Alt tuşu `⌥`'dir):

| Eylem | Gezgin | Mac |
| --- | --- | --- |
| Seçili öğeyi aç | `Enter` | `⌘↓` |
| Klasörü yeni sekmede aç | Orta tıklama | |
| Klasörü en üstte sabitlenmiş uygulamasıyla aç (Birlikte aç) | | `⌥` ile çift tıklama |
| Geri / İleri | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Bir düzey yukarı | `⌥↑` | `⌘↑` |
| Yeniden adlandır | `F2` | |
| Kes / Kopyala / Yapıştır | | `⌘X` / `⌘C` / `⌘V` |
| Bekleyen Kes işlemini iptal et | `Esc` | `Esc` |
| Yol olarak kopyala | | `⌥⌘C` |
| Geri Al / Yinele | | `⌘Z` / `⇧⌘Z` |
| Çöp Sepeti'ne taşı | `Delete (⌦)` | `⌘⌫` |
| Kalıcı olarak sil | `⇧Delete` | `⌥⌘⌫` |
| Çöp Sepetini Boşalt | | `⇧⌘⌫` |
| Yeni klasör / Yeni metin dosyası | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Adres çubuğunu düzenle | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Ara | `F3` | `⌘F` |
| Yenile | `F5` | `⌘R` |
| Özellikler | `⌥Enter` | `⌘I` |
| Tam sağ tıklama menüsü | `⇧F10` | `⌥` ile sağ tıklama |
| Önizleme bölmesi | `⌥P` | `⌥⌘P` |
| Ayrıntılar bölmesi | `⌥⇧P` | `⇧⌥⌘P` |
| Çift Bölme / bölme odağını değiştir | `F6` | `⌥⌘2` |
| Quick Look | | `Space`, `⌘Y` |
| Düzeni değiştir (1…8) / yakınlaştır | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Sunucuya Bağlan | | `⌘K` |
| İlk / Son öğe | `Home` / `End` | |
| Yeni / yeniden aç / çoğalt / kapat (sekme) | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Bu Mac / Giriş / Gizli öğeler | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Sürümler

Arbor, aynı kod tabanından iki sürüm oluşturur:

| | Doğrudan İndirme (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Dağıtım** | GitHub Releases (noter onaylı), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (ücretsiz) · [TestFlight Genel Beta](https://testflight.apple.com/join/hhZMEqaN) |
| **Sanal alan (sandbox)** | Hayır (standart macOS klasör izinlerini / Tam Disk Erişimi'ni kullanır) | Evet (bir klasörü ilk açtığınızda izin ister ve bunu güvenlik kapsamlı yer işaretiyle saklar) |
| **Güncellemeler** | Sparkle otomatik güncellemeleri | App Store |
| **Varsayılan klasör görüntüleyici olarak ayarlama** | Evet | Hayır (sanal alan kısıtlaması) |

---

## Kaynaktan Derleme

**Gereksinimler:** macOS 14+, Xcode 16+ ve [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Belirli bir klasörde veya dilde başlatma:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Mimari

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

## Lisans

Arbor, [MIT Lisansı](../../LICENSE) altında yayımlanan açık kaynaklı bir yazılımdır.
