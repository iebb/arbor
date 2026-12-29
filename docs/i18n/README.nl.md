<div align="center">

# Arbor

**De ervaring van Windows Verkenner, native gebouwd voor macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · **Nederlands** · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Echt knippen en plakken (`⌘X` / `⌘V`) · `Enter` om te openen · `F2` om de naam te wijzigen · Adresbalk met directe invoer · Ingebouwde 7z/ZIP/TAR-beheerder · Dubbel deelvenster · Prullenmand en Finder-tags · 20 talen · Native AppKit-snelheid

<br/>

**[Nieuwste versie downloaden](https://github.com/iebb/arbor/releases/latest)** · **[Website](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Openbare bèta via TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Detailweergave van Arbor met detaildeelvenster](../screenshots/details-en.png)

</div>

---

## Waarom Arbor?

Overstappen van Windows naar macOS betekent vaak dat je tientallen jaren aan gewoontes in bestandsbeheer opnieuw moet aanleren. **Arbor** brengt de volledige werkwijze van Verkenner in Windows 11 naar de Mac — vanaf nul geschreven in **Swift en AppKit** (geen Electron, geen webweergaven), zodat de app snel, licht en native blijft, met macOS-tabbladen, Quick Look, slepen en neerzetten met de Finder en de donkere modus.

- **Vertrouwde gewoontes:** `⌘X` / `⌘V` knippen en verplaatsen bestanden echt (geknipte items worden gedimd en `Esc` annuleert), `Enter` opent, `F2` wijzigt de naam (waarbij alleen de naam zonder extensie wordt geselecteerd) en `Backspace` gaat terug.
- **Volledige Verkenner-indeling:** mappenstructuur aan de linkerkant, klikbare padbalk met directe invoer van paden en `cmd`/`zsh`, optionele menubalk in het venster, Dubbel deelvenster (`⌥⌘2`), 8 indelingen voor pictogrammen, lijst, details en inhoud, samenvouwbare groepen, voorbeeld- en detaildeelvenster, en een statusbalk.
- **Ingebouwde archieven en krachtige hulpmiddelen:** comprimeer en pak `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` en `.tar` uit met een dialoogvenster **Toevoegen aan archief** in 7-Zip-stijl, dubbelklik op archieven om ze als mappen te doorbladeren, een dynamisch menu **Nieuw ▸** en **Eigenschappen** met meerdere tabbladen (bewerkbare bestandsnaam, EXIF, SHA-256/MD5-controlesommen, POSIX-bevoegdheden).
- **20 talen:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska en العربية — te wisselen in Instellingen, met de vertrouwde bewoordingen van Verkenner in Windows 11.

---

## Schermafbeeldingen

| Grote pictogrammen en detaildeelvenster (donkere modus) | Mapopties (Instellingen) |
| :---: | :---: |
| ![Foto's in donkere modus in Arbor](../screenshots/photos-dark-en.png) | ![Mapopties van Arbor](../screenshots/settings-en.png) |

| Samenvouwbare groepen | Venster Eigenschappen |
| :---: | :---: |
| ![Samenvouwbare groepen in Arbor](../screenshots/grouped-en.png) | ![Eigenschappen in Arbor](../screenshots/properties-en.png) |

<div align="center">

![Weergave Deze Mac in Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Schermafbeeldingen in vereenvoudigd Chinees</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Functies

### Vensters en navigatie
- **Native macOS-tabbladen en Dubbel deelvenster** — `⌘T`, de `+` in de tabbladbalk, `⇧⌘T` Gesloten tabblad opnieuw openen, Tabblad dupliceren, Andere tabbladen sluiten, of **middelklik** op een willekeurige map; schakel tabbladen uit in Instellingen als je liever vensters met één map gebruikt. Splits elk venster in twee naast elkaar met `⌥⌘2` (`F6` wisselt de focus), of schakel de optionele klassieke **menubalk in het venster** onder de titelbalk in.
- **Padbalk met directe invoer** — knoppen Terug, Vooruit, Omhoog en Vernieuwen; klikbare padonderdelen met vervolgkeuzelijsten voor submappen; automatisch overloopmenu `«`; rechtsklik op Terug/Vooruit voor de geschiedenis. Klik op een lege plek (of druk op `⌘L` / `⌥D` / `F4`) om paden te typen met automatische aanvulling van mappen (`~`, relatieve paden, paden tussen aanhalingstekens, `This Mac`, `Trash`, `\\server\share`, `smb://…`) of voer `cmd` / `zsh` uit om Terminal in de huidige map te openen.
- **Zoeken en filteren met Spotlight** — doorzoekt de huidige map en submappen terwijl je typt via Spotlight (`MDQuery`), met automatisch terugvallen op het bestandssysteem voor niet-geïndexeerde volumes, verborgen items en ZIP-archieven. Ondersteunt jokertekens (`*.pdf`, `IMG_????.jpg`) en filtersyntaxis (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Navigatiedeelvenster en Prullenmand** — Start, iCloud Drive, aan Snelle toegang vastgemaakte mappen, vaak gebruikte mappen, Deze Mac › stations › mappen, en **Prullenmand** (verwijderde items bekijken, **Zet terug** naar de oorspronkelijke map, slepen naar de prullenmand en **Prullenmand legen…**).
- **Opdrachtbalk en statusbalk** — `Nieuw ▾` · Knippen · Kopiëren · Plakken · Naam wijzigen · Delen · Verwijderen · `Sorteren ▾` · `Beeld ▾` · `⋯` · Voorbeeld · Details, plus een live aantal items, aantal en grootte van de selectie, en snelle schakelaars voor Details / Grote pictogrammen.

### Weergaven en deelvensters
- **Alle 8 Verkenner-indelingen** (`⌃⇧1`…`8`, vloeiend zoomen met `⌘+` / `⌘−`) — Extra grote, Grote, Normale en Kleine pictogrammen, Lijst, **Details**, Tegels en **Inhoud**. Elke map onthoudt zijn eigen indeling, sorteervolgorde en groepering.
- **Detailweergave en gedrag van lege ruimte** — Naam (met native **gekleurde stippen voor Finder-tags**), Gewijzigd op, Type, Grootte (in KB, zoals in Verkenner), Tags, Gemaakt op en Map (in zoekresultaten). Natuurlijke sortering (`file2` vóór `file10`), mappen bovenaan gegroepeerd, kolommen tonen/verbergen, verslepen om te herschikken, en *Alle kolommen passend maken*. Klikken, rechtsklikken of een selectiekader slepen voorbij de laatste kolom werkt als lege ruimte in de map, net als in Windows Verkenner.
- **Samenvouwbare groepen** — Groeperen op Naam, Gewijzigd op (*Vandaag*, *Gisteren*, *Vorige week*…), Type of Grootte (*Zeer klein*, *Klein*, *Gemiddeld*…). Klik op een groepskop om de groep samen te vouwen of uit te vouwen, of rechtsklik om alle groepen samen te vouwen of uit te vouwen.
- **Voorbeelddeelvenster (`⌥P`) en detaildeelvenster (`⌥⇧P`)** — voorbeelddeelvenster met Quick Look, of een detaildeelvenster in Windows 11-stijl met grote miniaturen, bestandstype, exacte grootte in bytes, live mapgrootte en aantal items, Finder-tags, afmetingen van afbeeldingen en video's, duur van audio en video, aantal pagina's van pdf's, datums en locatie.
- **Deze Mac** — snel overzicht van gebruikersmappen, gekoppelde stations met afgeronde capaciteitsbalken, toegewezen netwerklocaties en Favorieten.

### Bestandsbewerkingen en archieven
- **Echt knippen, kopiëren en plakken** — werkt samen met de Finder via het systeemklembord; geknipte items blijven gedimd tot ze worden geplakt (druk op `Esc` om te annuleren). Ondersteunt **Alias plakken** en naamgeving als `naam - kopie.ext` bij plakken op dezelfde plek.
- **Slimme conflictafhandeling en mappen samenvoegen** — Vervangen, Overslaan of Beide bewaren, met *Dit doen voor alle huidige items*. Bestaande mappen kunnen worden samengevoegd (de vraag wordt één keer op het hoogste niveau gesteld; geneste mappen worden zonder vragen samengevoegd en er wordt alleen gevraagd bij botsende bestanden).
- **Slepen en neerzetten** — binnen hetzelfde volume wordt verplaatst, naar een ander volume wordt gekopieerd; houd `⌥` ingedrukt om te kopiëren of `⌘` om te verplaatsen. Werkt binnen Arbor, tussen tabbladen en deelvensters, op de Prullenmand in de zijbalk en met de Finder.
- **Voorzieningen van geïnstalleerde apps** — het rechtsklikmenu bevat een submenu **Voorzieningen ▸** met de bestandsvoorzieningen en Automator-snelle taken die geïnstalleerde apps en je eigen workflows voor de selectie aanbieden (vergelijkingstools, terminals, archiveringsprogramma's…), inclusief de voorzieningen die Apple tot de Finder beperkt, omdat Arbor de plaats van de Finder inneemt. Voorzieningen die zijn uitgeschakeld in Systeeminstellingen › Toetsenbord › Toetscombinaties › Voorzieningen worden verborgen, en nieuw geïnstalleerde verschijnen binnen 30 seconden. Finder-extensies (zoals de menu's van Dropbox of OneDrive) werken alleen in de Finder en kunnen dus niet verschijnen. Kies de menu-indeling in Mapopties › Beeld: een volledig menu met gegroepeerde voorzieningen (standaard), een volledig menu met de voorzieningen één voor één, of het korte menu van Windows 11 met **Meer opties weergeven**. `⌥`-rechtsklik of `⇧F10` opent altijd het volledige menu.
- **Naam wijzigen ter plekke en in batch** — `F2` of een langzame tweede klik selecteert alleen de naam zonder extensie. Selecteer meerdere items en wijzig de naam van één ervan om `Holiday (1).jpg`, `Holiday (2).jpg`… te maken. Waarschuwt voordat een zichtbare extensie wordt gewijzigd.
- **Slim menu `Nieuw ▸`** — altijd beschikbare sjablonen voor Tekst, Markdown, Rich Text, Shellscript en ZIP-archief, plus automatisch gedetecteerde sjablonen voor Word, Excel, PowerPoint, LibreOffice en WPS die alleen verschijnen als die programma's zijn geïnstalleerd, en eigen sjablonen in `~/Library/Application Support/Arbor/Templates/`.
- **Ingebouwde archiefbeheerder voor 7z, ZIP en TAR** — dubbelklik op `.zip`-, `.7z`-, `.tar.gz`-, `.tar.bz2`-, `.tar.xz`- of `.tar`-archieven om ze als mappen te doorbladeren, met Quick Look via de spatiebalk en het uitpakken van afzonderlijke items. Comprimeer met snelle indelingen of met een dialoogvenster **Toevoegen aan archief…** in 7-Zip-stijl (compressieniveau, LZMA2/PPMd, solide archieven, splitsen in volumes, metadata uitsluiten en wachtwoordbeveiliging — AES-256 als 7-Zip is geïnstalleerd).
- **Openen met voor bestanden en mappen** — klik met de rechtermuisknop op een bestand, een map, een combinatie van beide of de lege ruimte in een map voor **Openen met ▸**. Hier staan de apps die aan macOS melden dat ze alle geselecteerde items kunnen openen, met voor bestanden de standaardapp van macOS bovenaan. **Kies een andere app…** opent een kiezer met alle geïnstalleerde apps onder Vastgezet, Voorgesteld en Andere apps, met zoekfunctie. De app die je daar opent, wordt bovenaan Openen met vastgezet voor dat bestandstype (mappen hebben een eigen lijst) totdat je hem losmaakt, en elke app kan uit de lijst worden verborgen. Voor bestanden van één type kan de kiezer een app ook de standaard in macOS maken (**Altijd deze app gebruiken om .ext-bestanden te openen**) en met **Standaard verwijderen** weer teruggaan naar de app die macOS gebruikte voordat Arbor deze wijzigde. Eigenschappen toont **Openen met … Wijzig…**, waarmee dezelfde kiezer wordt geopend. Arbor heeft geen ingebouwde kennis van welke app dan ook, dus een pas geïnstalleerde editor of IDE verschijnt zodra macOS ervan weet.
- **Finder-tags en Eigenschappen met meerdere tabbladen** — wijs macOS-kleurtags toe (`Red`…`Gray` of eigen tags) via het rechtsklikmenu **Tags ▸**, zie de gekleurde stippen in alle indelingen en filter met `tag:` bij het zoeken. **Eigenschappen** (`⌥Return` / `⌘I`) bevat een bewerkbaar bestandsnaamveld over de volle breedte, **Algemeen**, **Details** (EXIF + SHA-256/MD5-controlesommen op verzoek) en live POSIX-**Bevoegdheden**.
- **Veilig verwijderen, Prullenmand en volledig Ongedaan maken/Opnieuw** — `Delete` / `⌘⌫` verplaatst naar de Prullenmand; `⇧Delete` / `⌥⌘⌫` verwijdert permanent na bevestiging; `⇧⌘⌫` leegt de Prullenmand. `⌘Z` / `⇧⌘Z` maken in de hele app kopiëren, verplaatsen, naam wijzigen, verwijderen, nieuwe map/nieuw bestand en comprimeren ongedaan of voeren ze opnieuw uit.

### Netwerk, sneltoets en Mapopties
- **Netwerkshares** — Verbinden met server (`⌘K`) en Netwerkverbinding maken voor SMB, NFS, WebDAV en FTP (`\\server\share` of `smb://server/share`), met optioneel opnieuw verbinden bij het starten.
- **Overal openen** — optionele globale sneltoets (bijv. `⌥⌘E`, zoals `Win+E`) en *Arbor openen bij inloggen*.
- **Mapopties (`⌘,`)** — het dialoogvenster van Verkenner met 3 tabbladen (*Algemeen*, *Beeld*, *Zoeken*) met OK / Annuleren / Toepassen en Standaardwaarden herstellen: startlocatie, openen met één klik (met onderstreping bij aanwijzen), selectievakjes voor items, compacte weergave, extensies voor bekende bestandstypen verbergen, verborgen en beveiligde besturingssysteembestanden, vorige vensters herstellen bij het starten, gedrag van Backspace, typen in het zoekvak en meer.
- **Vensterknoppen in Windows-stijl (optioneel)** — via Mapopties › Beeld kunnen de verkeerslichten worden vervangen door de knoppen Minimaliseren, Maximaliseren / Vorige grootte en Sluiten van Windows 11 rechts in de titelbalk, met een rode Sluiten-knop bij aanwijzen. Standaard uitgeschakeld.
- **Welkomstscherm bij de eerste start** — op één pagina kiest u vensterknoppen in Mac- of Windows-stijl, het volledige of korte rechtsklikmenu en of bestandsextensies zichtbaar zijn, plus **Arbor gebruiken in plaats van Finder** en **Arbor openen bij inloggen**. Opnieuw openen kan via Help › **Welkomstscherm opnieuw weergeven**.
- **Arbor gebruiken in plaats van de Finder** — Mapopties › Algemeen › **Maak Arbor de standaard** stuurt **Toon in Finder** en soortgelijke opdrachten van andere apps (van editors, downloads in browsers enzovoort) naar Arbor, en vraagt macOS om ook mappen met Arbor te openen. Recente macOS-versies blijven de Finder gebruiken voor mappen die vanaf het bureaublad, het Dock en sommige apps worden geopend, en het dialoogvenster toont wat er is doorgevoerd. **Finder herstellen** maakt dit ongedaan. (Niet beschikbaar in de App Store-editie.)

---

## Sneltoetsen

Sneltoetsen van Verkenner werken naast de standaardsneltoetsen van de Mac (op een Mac-toetsenbord is Alt `⌥`):

| Actie | Verkenner | Mac |
| --- | --- | --- |
| Geselecteerd item openen | `Enter` | `⌘↓` |
| Map openen in nieuw tabblad | Middelklik | |
| Map openen in de bovenste vastgezette app (Openen met) | | `⌥`-dubbelklik |
| Terug / Vooruit | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Eén niveau omhoog | `⌥↑` | `⌘↑` |
| Naam wijzigen | `F2` | |
| Knippen / Kopiëren / Plakken | | `⌘X` / `⌘C` / `⌘V` |
| Lopende knipbewerking annuleren | `Esc` | `Esc` |
| Als pad kopiëren | | `⌥⌘C` |
| Ongedaan maken / Opnieuw | | `⌘Z` / `⇧⌘Z` |
| Naar Prullenmand verwijderen | `Delete (⌦)` | `⌘⌫` |
| Permanent verwijderen | `⇧Delete` | `⌥⌘⌫` |
| Prullenmand legen | | `⇧⌘⌫` |
| Nieuwe map / Nieuw tekstbestand | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Adresbalk bewerken | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Zoeken | `F3` | `⌘F` |
| Vernieuwen | `F5` | `⌘R` |
| Eigenschappen | `⌥Enter` | `⌘I` |
| Volledig rechtsklikmenu | `⇧F10` | `⌥`-rechtsklik |
| Voorbeelddeelvenster | `⌥P` | `⌥⌘P` |
| Detaildeelvenster | `⌥⇧P` | `⇧⌥⌘P` |
| Dubbel deelvenster / focus wisselen | `F6` | `⌥⌘2` |
| Quick Look | | `Space`, `⌘Y` |
| Indeling wisselen (1…8) / zoomen | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Verbinden met server | | `⌘K` |
| Eerste / laatste item | `Home` / `End` | |
| Tabblad nieuw / opnieuw openen / dupliceren / sluiten | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Deze Mac / Start / Verborgen items | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Edities

Arbor bouwt twee edities vanuit dezelfde codebase:

| | Directe download (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distributie** | GitHub Releases (genotariseerd), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (gratis) · [Openbare bèta via TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | Nee (gebruikt de standaard mapbevoegdheden van macOS / Volledige schijftoegang) | Ja (vraagt toestemming wanneer u een map voor het eerst opent en bewaart die via een security-scoped bladwijzer) |
| **Updates** | Automatische updates via Sparkle | App Store |
| **Instellen als standaard mapweergave** | Ja | Nee (beperking van de sandbox) |

---

## Bouwen vanuit de broncode

**Vereisten:** macOS 14+, Xcode 16+ en [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Starten in een bepaalde map of taal:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Architectuur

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

## Licentie

Arbor is opensourcesoftware, uitgebracht onder de [MIT-licentie](../../LICENSE).
