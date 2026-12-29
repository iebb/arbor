<div align="center">

# Arbor

**Eksplorator plików z Windows — natywnie dla macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · **Polski** · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Prawdziwe wycinanie i wklejanie (`⌘X` / `⌘V`) · `Enter` otwiera · `F2` zmienia nazwę · Pasek adresu z bezpośrednim wpisywaniem · Wbudowany menedżer 7z/ZIP/TAR · Widok dwupanelowy · Kosz i tagi Findera · 20 języków · Natywna szybkość AppKit

<br/>

**[Pobierz najnowszą wersję](https://github.com/iebb/arbor/releases/latest)** · **[Strona internetowa](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Publiczna beta w TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Widok Szczegóły w Arbor z okienkiem szczegółów](../screenshots/details-en.png)

</div>

---

## Dlaczego Arbor?

Przejście z Windows na macOS często oznacza konieczność oduczenia się nawyków zarządzania plikami wyrabianych przez dziesięciolecia. **Arbor** przenosi na Maca pełny sposób pracy Eksploratora plików z Windows 11 — napisany od zera w **Swift i AppKit** (bez Electrona i widoków webowych), dzięki czemu pozostaje szybki, lekki i natywny, z kartami macOS, Quick Look, przeciąganiem i upuszczaniem z Finderem oraz trybem ciemnym.

- **Znajome nawyki:** `⌘X` / `⌘V` naprawdę wycinają i przenoszą pliki (wycięte elementy są przygaszone, a `Esc` anuluje), `Enter` otwiera, `F2` zmienia nazwę (zaznaczając tylko nazwę bez rozszerzenia), a `Backspace` wraca wstecz.
- **Pełny układ Eksploratora:** drzewo folderów po lewej, klikalny pasek ścieżki z bezpośrednim wpisywaniem ścieżek i poleceń `cmd`/`zsh`, opcjonalny pasek menu w oknie, widok dwupanelowy (`⌥⌘2`), 8 układów (ikony, lista, szczegóły, zawartość), zwijane grupy, okienka podglądu i szczegółów oraz pasek stanu.
- **Wbudowane archiwa i zaawansowane narzędzia:** kompresuj i wyodrębniaj `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` i `.tar` w oknie **Dodaj do archiwum** w stylu 7-Zip, przeglądaj archiwa jak foldery po dwukrotnym kliknięciu, korzystaj z dynamicznego menu **Nowy ▸** i wielokartowych **Właściwości** (edytowalna nazwa pliku, EXIF, sumy kontrolne SHA-256/MD5, uprawnienia POSIX).
- **20 języków:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska i العربية — przełączane w Ustawieniach, z oryginalnym słownictwem Eksploratora plików z Windows 11.

---

## Zrzuty ekranu

| Duże ikony i okienko szczegółów (tryb ciemny) | Opcje folderów (Ustawienia) |
| :---: | :---: |
| ![Zdjęcia w trybie ciemnym w Arbor](../screenshots/photos-dark-en.png) | ![Opcje folderów w Arbor](../screenshots/settings-en.png) |

| Zwijane grupy | Okno Właściwości |
| :---: | :---: |
| ![Zwijane grupy w Arbor](../screenshots/grouped-en.png) | ![Właściwości w Arbor](../screenshots/properties-en.png) |

<div align="center">

![Widok Ten Mac w Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Zrzuty ekranu w języku chińskim uproszczonym</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Funkcje

### Okna i nawigacja
- **Natywne karty macOS i widok dwupanelowy** — `⌘T`, przycisk `+` na pasku kart, `⇧⌘T` Otwórz ponownie zamkniętą kartę, Powiel kartę, Zamknij pozostałe karty lub **kliknięcie środkowym przyciskiem** dowolnego folderu; jeśli wolisz okna z jednym folderem, wyłącz karty w Ustawieniach. Podziel dowolne okno na dwa obok siebie za pomocą `⌥⌘2` (`F6` przełącza fokus) lub włącz opcjonalny, klasyczny **pasek menu w oknie** pod paskiem tytułu.
- **Pasek adresu ze ścieżką i bezpośrednim wpisywaniem** — przyciski Wstecz, Dalej, W górę i Odśwież; klikalne segmenty ścieżki z rozwijanymi listami podfolderów; automatyczne menu przepełnienia `«`; kliknięcie prawym przyciskiem Wstecz/Dalej pokazuje historię. Kliknij puste miejsce (lub naciśnij `⌘L` / `⌥D` / `F4`), aby wpisać ścieżkę z autouzupełnianiem folderów (`~`, ścieżki względne, ścieżki w cudzysłowach, `This Mac`, `Trash`, `\\server\share`, `smb://…`), albo wpisz `cmd` / `zsh`, aby otworzyć Terminal w bieżącym folderze.
- **Wyszukiwanie i filtry oparte na Spotlight** — przeszukuje bieżący folder i podfoldery w trakcie pisania za pomocą Spotlight (`MDQuery`), z automatycznym przejściem na przeszukiwanie systemu plików dla nieindeksowanych woluminów, ukrytych elementów i archiwów ZIP. Obsługuje symbole wieloznaczne (`*.pdf`, `IMG_????.jpg`) i składnię filtrów (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Okienko nawigacji i Kosz** — Strona główna, iCloud Drive, foldery przypięte do Szybkiego dostępu, często używane foldery, Ten Mac › dyski › foldery oraz **Kosz** (przeglądanie usuniętych elementów, **Przywróć** do pierwotnego folderu, przeciąganie do kosza i **Opróżnij Kosz…**).
- **Pasek poleceń i pasek stanu** — `Nowy ▾` · Wytnij · Kopiuj · Wklej · Zmień nazwę · Udostępnij · Usuń · `Sortuj ▾` · `Widok ▾` · `⋯` · Podgląd · Szczegóły, a także bieżąca liczba elementów, liczba i rozmiar zaznaczenia oraz szybkie przełączniki Szczegóły / Duże ikony.

### Widoki i okienka
- **Wszystkie 8 układów Eksploratora** (`⌃⇧1`…`8`, płynne powiększanie za pomocą `⌘+` / `⌘−`) — Bardzo duże, Duże, Średnie i Małe ikony, Lista, **Szczegóły**, Kafelki i **Zawartość**. Każdy folder zapamiętuje własny układ, kolejność sortowania i grupowanie.
- **Widok Szczegóły i obsługa pustego miejsca** — Nazwa (z natywnymi **kolorowymi kropkami tagów Findera**), Data modyfikacji, Typ, Rozmiar (w KB, jak w Eksploratorze), Tagi, Data utworzenia i Folder (w wynikach wyszukiwania). Sortowanie naturalne (`file2` przed `file10`), foldery grupowane na początku, pokazywanie/ukrywanie kolumn, zmiana ich kolejności przeciąganiem oraz *Dopasuj wszystkie kolumny*. Kliknięcie, kliknięcie prawym przyciskiem lub zaznaczanie ramką za ostatnią kolumną działa jak puste miejsce w folderze — dokładnie jak w Eksploratorze Windows.
- **Zwijane grupy** — Grupuj według nazwy, daty modyfikacji (*Dzisiaj*, *Wczoraj*, *W zeszłym tygodniu*…), typu lub rozmiaru (*Drobny*, *Mały*, *Średni*…). Kliknij nagłówek grupy, aby ją zwinąć lub rozwinąć, albo kliknij prawym przyciskiem, aby zwinąć lub rozwinąć wszystkie.
- **Okienko podglądu (`⌥P`) i okienko szczegółów (`⌥⇧P`)** — okienko podglądu Quick Look albo okienko szczegółów w stylu Windows 11 z dużymi miniaturami, typem pliku, dokładnym rozmiarem w bajtach, rozmiarem folderu i liczbą elementów liczonymi na bieżąco, tagami Findera, wymiarami obrazów i filmów, czasem trwania audio i wideo, liczbą stron PDF, datami i lokalizacją.
- **Ten Mac** — szybki przegląd folderów użytkownika, zamontowanych dysków z zaokrąglonymi paskami zajętości, zmapowanych lokalizacji sieciowych i Ulubionych.

### Operacje na plikach i archiwa
- **Prawdziwe wycinanie, kopiowanie i wklejanie** — współpracuje z Finderem przez systemowy schowek; wycięte elementy pozostają przygaszone do momentu wklejenia (naciśnij `Esc`, aby anulować). Obsługuje **Wklej alias** oraz nazwy w stylu `nazwa — kopia.ext` przy wklejaniu w tym samym miejscu.
- **Inteligentne rozwiązywanie konfliktów i scalanie folderów** — Zastąp, Pomiń lub Zachowaj oba, z opcją *Zrób to dla wszystkich bieżących elementów*. Istniejące foldery można scalać (pytanie pada raz na najwyższym poziomie; zagnieżdżone foldery scalają się bez pytania, a zapytanie pojawia się tylko przy kolidujących plikach).
- **Przeciąganie i upuszczanie** — w obrębie tego samego woluminu przenosi, między woluminami kopiuje; przytrzymaj `⌥`, aby skopiować, lub `⌘`, aby przenieść. Działa w Arbor, między kartami i panelami, na Kosz na pasku bocznym oraz z Finderem.
- **Usługi z zainstalowanych aplikacji** — menu prawego przycisku zawiera podmenu **Usługi ▸** z usługami plikowymi i szybkimi czynnościami Automatora, które zainstalowane aplikacje i Twoje własne procesy oferują dla zaznaczenia (narzędzia do porównywania, terminale, archiwizatory…), w tym te, które Apple ogranicza do Findera — bo Arbor zastępuje Findera. Usługi wyłączone w Ustawieniach systemowych › Klawiatura › Skróty klawiszowe › Usługi są ukryte, a nowo zainstalowane pojawiają się w ciągu 30 sekund. Rozszerzenia Findera (takie jak menu Dropbox czy OneDrive) działają tylko w Finderze, więc nie mogą się pojawić. Układ menu wybierzesz w Opcjach folderów › Widok: pełne menu z usługami zgrupowanymi (domyślnie), pełne menu z usługami wymienionymi pojedynczo lub krótkie menu z Windows 11 z pozycją **Pokaż więcej opcji**. `⌥`-kliknięcie prawym przyciskiem lub `⇧F10` zawsze otwiera pełne menu.
- **Zmiana nazwy w miejscu i zbiorcza** — `F2` lub powolne drugie kliknięcie zaznacza tylko nazwę bez rozszerzenia. Zaznacz kilka elementów i zmień nazwę jednego z nich, aby utworzyć `Holiday (1).jpg`, `Holiday (2).jpg`… Ostrzega przed zmianą widocznego rozszerzenia.
- **Inteligentne menu `Nowy ▸`** — zawsze dostępne szablony: Tekst, Markdown, Rich Text, Skrypt powłoki i Archiwum ZIP, a także automatycznie wykrywane szablony Word, Excel, PowerPoint, LibreOffice i WPS widoczne tylko wtedy, gdy programy są zainstalowane, oraz własne szablony użytkownika w `~/Library/Application Support/Arbor/Templates/`.
- **Wbudowany menedżer archiwów 7z, ZIP i TAR** — kliknij dwukrotnie archiwum `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz` lub `.tar`, aby przeglądać je jak folder, z Quick Look pod spacją i wyodrębnianiem pojedynczych elementów. Kompresuj w szybkich formatach lub w oknie **Dodaj do archiwum…** w stylu 7-Zip (poziom kompresji, LZMA2/PPMd, archiwa ciągłe, podział na woluminy, pomijanie metadanych i ochrona hasłem — AES-256, gdy zainstalowany jest 7-Zip).
- **Otwórz za pomocą dla plików i folderów** — kliknij prawym przyciskiem dowolny plik, folder, ich połączenie lub puste miejsce w folderze, aby wybrać **Otwórz za pomocą ▸**. Lista zawiera aplikacje, które zgłaszają macOS, że potrafią otworzyć wszystkie zaznaczone elementy, a w przypadku plików na pierwszym miejscu jest domyślna aplikacja macOS. **Wybierz inną aplikację…** otwiera okno wyboru ze wszystkimi zainstalowanymi aplikacjami w sekcjach Przypięte, Sugerowane i Inne aplikacje, z wyszukiwaniem. Aplikacja otwarta w tym oknie zostaje przypięta na górze listy Otwórz za pomocą dla danego typu pliku (foldery mają własną listę), dopóki jej nie odepniesz, a każdą aplikację można ukryć na liście. W przypadku plików jednego typu okno wyboru może też ustawić aplikację jako domyślną w macOS (**Zawsze używaj tej aplikacji do otwierania plików .ext**) i ponownie wybrać **Usuń domyślną**, przywracając aplikację, której macOS używał, zanim Arbor ją zmienił. Właściwości pokazują **Otwierany za pomocą … Zmień…**, co otwiera to samo okno wyboru. Arbor nie ma wbudowanej wiedzy o żadnej aplikacji, więc nowo zainstalowany edytor lub IDE pojawia się, gdy tylko macOS się o nim dowie.
- **Tagi Findera i wielokartowe Właściwości** — przypisuj kolorowe tagi macOS (`Red`…`Gray` lub własne tagi) z menu prawego przycisku **Tagi ▸**, oglądaj kolorowe kropki we wszystkich układach i filtruj za pomocą `tag:` w wyszukiwaniu. **Właściwości** (`⌥Return` / `⌘I`) oferują edytowalne pole nazwy pliku na całą szerokość, karty **Ogólne**, **Szczegóły** (EXIF + sumy kontrolne SHA-256/MD5 na żądanie) i bieżące **Uprawnienia** POSIX.
- **Bezpieczne usuwanie, Kosz i pełne Cofnij/Ponów** — `Delete` / `⌘⌫` przenosi do Kosza; `⇧Delete` / `⌥⌘⌫` usuwa trwale po potwierdzeniu; `⇧⌘⌫` opróżnia Kosz. `⌘Z` / `⇧⌘Z` w całej aplikacji cofają i ponawiają kopiowanie, przenoszenie, zmianę nazwy, usuwanie, tworzenie folderów/plików i kompresję.

### Sieć, skrót globalny i Opcje folderów
- **Udziały sieciowe** — Połącz z serwerem (`⌘K`) i Mapuj dysk sieciowy dla SMB, NFS, WebDAV i FTP (`\\server\share` lub `smb://server/share`), z opcjonalnym ponownym łączeniem przy uruchomieniu.
- **Otwieranie z dowolnego miejsca** — opcjonalny globalny skrót klawiszowy (np. `⌥⌘E`, jak `Win+E`) i *Otwórz Arbor przy logowaniu*.
- **Opcje folderów (`⌘,`)** — trzykartowe okno Eksploratora (*Ogólne*, *Widok*, *Wyszukiwanie*) z przyciskami OK / Anuluj / Zastosuj i Przywróć domyślne: lokalizacja startowa, otwieranie pojedynczym kliknięciem (z podkreśleniem po najechaniu), pola wyboru elementów, widok kompaktowy, ukrywanie rozszerzeń znanych typów plików, ukryte i chronione pliki systemu operacyjnego, przywracanie poprzednich okien przy uruchamianiu, działanie klawisza Backspace, wpisywanie w pole wyszukiwania i wiele więcej.
- **Przyciski okna w stylu Windows (opcjonalne)** — w Opcjach folderów › Widok można zastąpić „sygnalizację świetlną” przyciskami Minimalizuj, Maksymalizuj / Przywróć w dół i Zamknij z Windows 11 po prawej stronie paska tytułu, z czerwonym przyciskiem Zamknij po najechaniu. Domyślnie wyłączone.
- **Ekran powitalny przy pierwszym uruchomieniu** — na jednej stronie wybierzesz przyciski okna w stylu Mac lub Windows, pełne lub krótkie menu prawego przycisku i widoczność rozszerzeń plików, a także **Używaj Arbor zamiast Findera** i **Otwórz Arbor przy logowaniu**. Wrócisz do niego przez Pomoc › **Pokaż ponownie ekran powitalny**.
- **Arbor zamiast Findera** — Opcje folderów › Ogólne › **Ustaw Arbor jako domyślny** kieruje do Arbor polecenia **Pokaż w Finderze** i podobne z innych aplikacji (edytorów, pobranych plików w przeglądarkach itd.) oraz prosi macOS o otwieranie folderów również w Arbor. Najnowsze wersje macOS nadal używają Findera dla folderów otwieranych z biurka, Docka i niektórych aplikacji, a okno pokazuje, co zostało zastosowane. **Przywróć Findera** cofa tę zmianę. (Niedostępne w wersji z App Store).

---

## Skróty klawiszowe

Skróty Eksploratora działają razem ze standardowymi skrótami Maca (na klawiaturze Maca Alt to `⌥`):

| Czynność | Eksplorator | Mac |
| --- | --- | --- |
| Otwórz zaznaczony element | `Enter` | `⌘↓` |
| Otwórz folder w nowej karcie | Kliknięcie środkowym przyciskiem | |
| Otwórz folder w pierwszej przypiętej aplikacji (Otwórz za pomocą) | | `⌥`-dwukrotne kliknięcie |
| Wstecz / Dalej | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Poziom wyżej | `⌥↑` | `⌘↑` |
| Zmień nazwę | `F2` | |
| Wytnij / Kopiuj / Wklej | | `⌘X` / `⌘C` / `⌘V` |
| Anuluj oczekujące wycięcie | `Esc` | `Esc` |
| Kopiuj jako ścieżkę | | `⌥⌘C` |
| Cofnij / Ponów | | `⌘Z` / `⇧⌘Z` |
| Usuń do Kosza | `Delete (⌦)` | `⌘⌫` |
| Usuń trwale | `⇧Delete` | `⌥⌘⌫` |
| Opróżnij Kosz | | `⇧⌘⌫` |
| Nowy folder / Nowy plik tekstowy | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Edytuj pasek adresu | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Wyszukaj | `F3` | `⌘F` |
| Odśwież | `F5` | `⌘R` |
| Właściwości | `⌥Enter` | `⌘I` |
| Pełne menu prawego przycisku | `⇧F10` | `⌥`-kliknięcie prawym przyciskiem |
| Okienko podglądu | `⌥P` | `⌥⌘P` |
| Okienko szczegółów | `⌥⇧P` | `⇧⌥⌘P` |
| Widok dwupanelowy / przełącz fokus panelu | `F6` | `⌥⌘2` |
| Quick Look | | `Space`, `⌘Y` |
| Zmień układ (1…8) / powiększenie | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Połącz z serwerem | | `⌘K` |
| Pierwszy / ostatni element | `Home` / `End` | |
| Nowa / ponownie otwórz / powiel / zamknij kartę | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Ten Mac / Strona główna / Ukryte elementy | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Wersje

Z tego samego kodu źródłowego powstają dwie wersje Arbor:

| | Pobieranie bezpośrednie (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Dystrybucja** | GitHub Releases (notaryzowane), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (bezpłatnie) · [Publiczna beta w TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Piaskownica** | Nie (korzysta ze standardowych uprawnień macOS do folderów / pełnego dostępu do dysku) | Tak (pyta o zgodę przy pierwszym otwarciu folderu i zachowuje ją za pomocą zakładki o zakresie zabezpieczeń) |
| **Aktualizacje** | Automatyczne aktualizacje przez Sparkle | App Store |
| **Ustawienie jako domyślnej przeglądarki folderów** | Tak | Nie (ograniczenie piaskownicy) |

---

## Kompilacja ze źródeł

**Wymagania:** macOS 14+, Xcode 16+ i [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Uruchamianie w określonym folderze lub języku:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Architektura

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

## Licencja

Arbor to oprogramowanie open source udostępniane na [licencji MIT](../../LICENSE).
