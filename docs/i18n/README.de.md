<div align="center">

# Arbor

**Das Erlebnis des Windows-Datei-Explorers – nativ für macOS entwickelt.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · **Deutsch** · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Echtes Ausschneiden & Einfügen (`⌘X` / `⌘V`) · `Enter` zum Öffnen · `F2` zum Umbenennen · Adressleiste mit Direkteingabe · Integrierte 7z/ZIP/TAR-Archivverwaltung · Zweispaltige Ansicht · Papierkorb & Finder-Tags · 20 Sprachen · Native AppKit-Geschwindigkeit

<br/>

**[Neueste Version herunterladen](https://github.com/iebb/arbor/releases/latest)** · **[Website](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Öffentliche TestFlight-Beta](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Arbor in der Detailansicht mit Detailbereich](../screenshots/details-en.png)

</div>

---

## Warum Arbor?

Wer von Windows zu macOS wechselt, muss oft jahrzehntelang eingeübte Handgriffe bei der Dateiverwaltung neu lernen. **Arbor** bringt den vollständigen Arbeitsablauf des Windows 11-Datei-Explorers auf den Mac – von Grund auf in **Swift und AppKit** geschrieben (ohne Electron, ohne Web-Views), damit die App schnell, schlank und nativ bleibt, mit macOS-Tabs, Übersicht (Quick Look), Drag & Drop mit dem Finder und dunklem Erscheinungsbild.

- **Vertraute Handgriffe:** `⌘X` / `⌘V` schneidet Dateien wirklich aus und verschiebt sie (ausgeschnittene Elemente werden abgeblendet, `Esc` bricht ab), `Enter` öffnet, `F2` benennt um (wobei nur der Name ohne Erweiterung markiert wird) und `Backspace` geht zurück.
- **Das komplette Explorer-Layout:** Ordnerbaum links, anklickbare Adressleiste mit direkter Pfad- sowie `cmd`/`zsh`-Eingabe, optionale Menüleiste im Fenster, zweispaltige Ansicht (`⌥⌘2`), 8 Layouts (Symbole, Liste, Details, Inhalt), einklappbare Gruppen, Vorschaufenster und Detailbereich sowie Statusleiste.
- **Integrierte Archive & Profiwerkzeuge:** Komprimieren und extrahieren Sie `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` und `.tar` mit einem Dialog **Zu Archiv hinzufügen** im Stil von 7-Zip, öffnen Sie Archive per Doppelklick und durchsuchen Sie sie wie Ordner, nutzen Sie ein dynamisches Menü **Neu ▸** und **Eigenschaften** mit mehreren Registerkarten (bearbeitbarer Dateiname, EXIF, SHA-256/MD5-Prüfsummen, POSIX-Zugriffsrechte).
- **20 Sprachen:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska und العربية – in den Einstellungen umschaltbar und mit den originalen Begriffen des Windows 11-Datei-Explorers.

---

## Bildschirmfotos

| Große Symbole & Detailbereich (dunkles Erscheinungsbild) | Ordneroptionen (Einstellungen) |
| :---: | :---: |
| ![Fotos in Arbor im dunklen Erscheinungsbild](../screenshots/photos-dark-en.png) | ![Ordneroptionen von Arbor](../screenshots/settings-en.png) |

| Einklappbare Gruppen | Dialog „Eigenschaften“ |
| :---: | :---: |
| ![Einklappbare Gruppen in Arbor](../screenshots/grouped-en.png) | ![Eigenschaften in Arbor](../screenshots/properties-en.png) |

<div align="center">

![Ansicht „Dieser Mac“ in Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Bildschirmfotos auf vereinfachtem Chinesisch</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Funktionen

### Fenster & Navigation
- **Native macOS-Tabs & zweispaltige Ansicht** – `⌘T`, `+` in der Tableiste, `⇧⌘T` Geschlossenen Tab wieder öffnen, Tab duplizieren, Andere Tabs schließen oder ein **Mittelklick** auf einen beliebigen Ordner; wer lieber Fenster mit nur einem Ordner möchte, schaltet Tabs in den Einstellungen aus. Teilen Sie jedes Fenster mit `⌥⌘2` in zwei Bereiche nebeneinander (`F6` wechselt den Fokus), oder aktivieren Sie die klassische **Menüleiste im Fenster** unterhalb der Titelleiste.
- **Adressleiste mit Pfadsegmenten und Direkteingabe** – Schaltflächen für Zurück, Vorwärts, Nach oben und Aktualisieren; anklickbare Pfadsegmente mit Unterordner-Menüs; automatisches Überlaufmenü `«`; Rechtsklick auf Zurück/Vorwärts zeigt den Verlauf. Klicken Sie auf eine freie Stelle (oder drücken Sie `⌘L` / `⌥D` / `F4`), um Pfade mit Ordner-Autovervollständigung einzugeben (`~`, relative Pfade, Pfade in Anführungszeichen, `This Mac`, `Trash`, `\\server\share`, `smb://…`), oder geben Sie `cmd` / `zsh` ein, um Terminal im aktuellen Ordner zu öffnen.
- **Suche & Filter auf Basis von Spotlight** – Durchsucht den aktuellen Ordner samt Unterordnern schon während der Eingabe mit Spotlight (`MDQuery`) und greift bei nicht indizierten Volumes, ausgeblendeten Elementen und ZIP-Archiven automatisch auf das Dateisystem zurück. Unterstützt Platzhalter (`*.pdf`, `IMG_????.jpg`) und Filtersyntax (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Navigationsbereich & Papierkorb** – Start, iCloud Drive, an den Schnellzugriff angeheftete Ordner, häufig verwendete Ordner, Dieser Mac › Laufwerke › Ordner sowie **Papierkorb** (gelöschte Elemente durchsuchen, **Zurücklegen** an den ursprünglichen Ort, per Drag & Drop in den Papierkorb legen und **Papierkorb leeren…**).
- **Befehlsleiste & Statusleiste** – `Neu ▾` · Ausschneiden · Kopieren · Einfügen · Umbenennen · Teilen · Löschen · `Sortieren ▾` · `Ansicht ▾` · `⋯` · Vorschau · Details, dazu die aktuelle Elementanzahl, Anzahl und Größe der Auswahl sowie Schnellumschalter für Details / Große Symbole.

### Ansichten & Bereiche
- **Alle 8 Explorer-Layouts** (`⌃⇧1`…`8`, stufenloser Zoom mit `⌘+` / `⌘−`) – Extra große, Große, Mittelgroße und Kleine Symbole, Liste, **Details**, Kacheln und **Inhalt**. Jeder Ordner merkt sich sein eigenes Layout, seine Sortierung und Gruppierung.
- **Detailansicht & freie Fläche wie unter Windows** – Name (mit nativen **Farbpunkten der Finder-Tags**), Änderungsdatum, Typ, Größe (in KB, wie im Explorer), Tags, Erstelldatum und Ordner (in Suchergebnissen). Natürliche Sortierung (`file2` vor `file10`), Ordner zuerst, Spalten ein- und ausblenden, per Ziehen neu anordnen und *Alle Spalten optimal anpassen*. Klicks, Rechtsklicks und Auswahlrahmen rechts neben der letzten Spalte wirken wie auf einer freien Stelle im Ordner – genau wie im Windows-Explorer.
- **Einklappbare Gruppen** – Gruppieren nach Name, Änderungsdatum (*Heute*, *Gestern*, *Letzte Woche*…), Typ oder Größe (*Winzig*, *Klein*, *Mittel*…). Ein Klick auf eine Gruppenüberschrift klappt sie ein oder aus; per Rechtsklick lassen sich alle Gruppen ein- oder ausklappen.
- **Vorschaufenster (`⌥P`) & Detailbereich (`⌥⇧P`)** – Vorschaufenster mit Übersicht (Quick Look) oder ein Detailbereich im Stil von Windows 11 mit großen Miniaturen, Dateityp, exakter Größe in Byte, live berechneter Ordnergröße und Elementanzahl, Finder-Tags, Bild- und Videoabmessungen, Audio- und Videodauer, PDF-Seitenzahl, Datumsangaben und Speicherort.
- **Dieser Mac** – Schneller Überblick über Benutzerordner, angeschlossene Laufwerke mit abgerundeten Kapazitätsbalken, verbundene Netzwerkadressen und Favoriten.

### Dateivorgänge & Archive
- **Echtes Ausschneiden, Kopieren & Einfügen** – Funktioniert über die Systemzwischenablage auch mit dem Finder; ausgeschnittene Elemente bleiben bis zum Einfügen abgeblendet (`Esc` bricht ab). Unterstützt **Alias einfügen** und die Benennung `name - Copy.ext` beim Einfügen am selben Ort.
- **Intelligente Konfliktbehandlung & Zusammenführen von Ordnern** – Ersetzen, Überspringen oder Beide behalten, mit *Für alle aktuellen Elemente durchführen*. Vorhandene Ordner lassen sich zusammenführen (die Frage kommt nur einmal auf oberster Ebene; Unterordner werden stillschweigend zusammengeführt, nachgefragt wird nur bei kollidierenden Dateien).
- **Drag & Drop** – Auf demselben Volume wird verschoben, zwischen verschiedenen Volumes kopiert; mit gedrückter `⌥`-Taste wird kopiert, mit `⌘` verschoben. Funktioniert innerhalb von Arbor, zwischen Tabs und Bereichen, auf den Papierkorb in der Seitenleiste und mit dem Finder.
- **Dienste installierter Apps** – Das Kontextmenü enthält ein Untermenü **Dienste ▸** mit den Dateidiensten und Automator-Schnellaktionen, die installierte Apps und Ihre eigenen Arbeitsabläufe für die Auswahl anbieten (Vergleichstools, Terminals, Packprogramme…), einschließlich derer, die Apple auf den Finder beschränkt – denn Arbor tritt an die Stelle des Finders. Dienste, die unter Systemeinstellungen › Tastatur › Tastaturkurzbefehle › Dienste deaktiviert sind, werden ausgeblendet, und neu installierte erscheinen innerhalb von 30 Sekunden. Finder-Erweiterungen (etwa die Menüs von Dropbox oder OneDrive) laufen nur im Finder und können daher nicht erscheinen. Das Menülayout wählen Sie unter Ordneroptionen › Ansicht: ein vollständiges Menü mit gruppierten Diensten (Standard), ein vollständiges Menü mit einzeln aufgeführten Diensten oder das kurze Menü von Windows 11 mit **Weitere Optionen anzeigen**. Ein Rechtsklick mit `⌥` oder `⇧F10` öffnet immer das vollständige Menü.
- **Direktes Umbenennen & Stapelumbenennung** – `F2` oder ein langsamer zweiter Klick markiert nur den Namen ohne Erweiterung. Markieren Sie mehrere Elemente und benennen Sie eines um, um `Holiday (1).jpg`, `Holiday (2).jpg`… zu erzeugen. Vor dem Ändern einer sichtbaren Erweiterung erscheint eine Warnung.
- **Intelligentes Menü `Neu ▸`** – Stets verfügbare Vorlagen für Text, Markdown, Rich Text, Shell-Skript und ZIP-Archiv, dazu automatisch erkannte Vorlagen für Word, Excel, PowerPoint, LibreOffice und WPS, die nur angezeigt werden, wenn die Programme installiert sind, sowie eigene Vorlagen in `~/Library/Application Support/Arbor/Templates/`.
- **Integrierte 7z-, ZIP- & TAR-Archivverwaltung** – Öffnen Sie `.zip`-, `.7z`-, `.tar.gz`-, `.tar.bz2`-, `.tar.xz`- oder `.tar`-Archive per Doppelklick und durchsuchen Sie sie wie Ordner, mit Übersicht per Leertaste und Extraktion einzelner Einträge. Komprimieren Sie mit Schnellformaten oder über einen Dialog **Zu Archiv hinzufügen…** im Stil von 7-Zip (Kompressionsstärke, LZMA2/PPMd, solide Archive, Aufteilung in Teildateien, Ausschluss von Metadaten und Kennwortschutz – AES-256, wenn 7-Zip installiert ist).
- **Öffnen mit für Dateien und Ordner** – Ein Rechtsklick auf eine Datei, einen Ordner, eine gemischte Auswahl oder eine freie Stelle im Ordner zeigt **Öffnen mit ▸**. Aufgeführt werden die Apps, die gegenüber macOS angeben, alle ausgewählten Elemente öffnen zu können – bei Dateien steht die macOS-Standard-App an erster Stelle. **Andere App auswählen…** öffnet eine Auswahl aller installierten Apps, gegliedert in Angeheftet, Vorgeschlagen und Andere Apps, mit Suchfunktion. Die App, die Sie dort öffnen, wird für diesen Dateityp oben in „Öffnen mit“ angeheftet (Ordner haben eine eigene Liste), bis Sie sie wieder lösen; jede App lässt sich auch aus der Liste ausblenden. Bei Dateien eines einzigen Typs kann die Auswahl eine App außerdem zum macOS-Standard machen (**Immer diese App zum Öffnen von .ext-Dateien verwenden**) und dies mit **Standard entfernen** rückgängig machen, wodurch wieder die App gilt, die macOS vor der Änderung durch Arbor verwendet hat. In den Eigenschaften steht **Öffnen mit … Ändern…**, was dieselbe Auswahl öffnet. Arbor hat keinerlei eingebautes Wissen über bestimmte Apps – ein neu installierter Editor oder eine IDE erscheint, sobald macOS davon weiß.
- **Finder-Tags & Eigenschaften mit mehreren Registerkarten** – Weisen Sie macOS-Farbtags (`Red`…`Gray` oder eigene Tags) über das Kontextmenü **Tags ▸** zu, sehen Sie die Farbpunkte in allen Layouts und filtern Sie in der Suche mit `tag:`. **Eigenschaften** (`⌥Return` / `⌘I`) bietet ein bearbeitbares Dateinamenfeld über die volle Breite, die Registerkarten **Allgemein**, **Details** (EXIF und SHA-256/MD5-Prüfsummen auf Abruf) sowie live bearbeitbare POSIX-**Zugriffsrechte**.
- **Sicheres Löschen, Papierkorb & vollständiges Rückgängig/Wiederholen** – `Delete` / `⌘⌫` legt Elemente in den Papierkorb; `⇧Delete` / `⌥⌘⌫` löscht nach Bestätigung endgültig; `⇧⌘⌫` leert den Papierkorb. `⌘Z` / `⇧⌘Z` macht appweit Kopieren, Verschieben, Umbenennen, Löschen, neue Ordner/Dateien und Komprimieren rückgängig bzw. wiederholt sie.

### Netzwerk, Tastenkürzel & Ordneroptionen
- **Netzwerkfreigaben** – Mit Server verbinden (`⌘K`) und Netzlaufwerk verbinden für SMB, NFS, WebDAV und FTP (`\\server\share` oder `smb://server/share`), auf Wunsch mit erneuter Verbindung beim Start.
- **Von überall öffnen** – Optionales globales Tastenkürzel (z. B. `⌥⌘E`, wie `Win+E`) und *Arbor bei der Anmeldung öffnen*.
- **Ordneroptionen (`⌘,`)** – Der Explorer-Dialog mit 3 Registerkarten (*Allgemein*, *Ansicht*, *Suchen*) mit OK / Abbrechen / Übernehmen und Standardwerte wiederherstellen: Startort, Öffnen durch einfachen Klick (mit Unterstreichung beim Zeigen), Elementkontrollkästchen, kompakte Ansicht, Erweiterungen bei bekannten Dateitypen ausblenden, versteckte und geschützte Systemdateien, vorherige Ordnerfenster beim Start wiederherstellen, Verhalten der Rücktaste, Eingabe direkt ins Suchfeld und vieles mehr.
- **Fensterschaltflächen wie unter Windows (optional)** – Unter Ordneroptionen › Ansicht lassen sich die Ampel-Schaltflächen durch die Schaltflächen Minimieren, Maximieren / Verkleinern und Schließen von Windows 11 rechts in der Titelleiste ersetzen, mit rotem Schließen beim Darüberfahren. Standardmäßig ausgeschaltet.
- **Willkommensseite beim ersten Start** – Auf einer Seite wählen Sie Fensterschaltflächen im Mac- oder Windows-Stil, das vollständige oder kurze Kontextmenü und ob Dateinamenerweiterungen angezeigt werden; dazu **Arbor statt Finder verwenden** und **Arbor bei der Anmeldung öffnen**. Hilfe › **Willkommensseite erneut anzeigen** ruft sie wieder auf.
- **Arbor statt Finder verwenden** – Ordneroptionen › Allgemein › **Arbor als Standard festlegen** leitet **Im Finder zeigen** und ähnliche Befehle anderer Apps (aus Editoren, den Downloads von Browsern usw.) an Arbor weiter und bittet macOS, auch Ordner mit Arbor zu öffnen. Neuere macOS-Versionen behalten den Finder für Ordner, die vom Schreibtisch, aus dem Dock und aus einigen Apps geöffnet werden; der Dialog zeigt, was wirksam wurde. **Finder wiederherstellen** macht die Änderung rückgängig. (In der App-Store-Edition nicht verfügbar.)

---

## Tastaturkurzbefehle

Explorer-Kurzbefehle funktionieren zusätzlich zu den üblichen Mac-Kurzbefehlen (auf einer Mac-Tastatur entspricht Alt der Taste `⌥`):

| Aktion | Explorer | Mac |
| --- | --- | --- |
| Ausgewähltes Element öffnen | `Enter` | `⌘↓` |
| Ordner in neuem Tab öffnen | Mittelklick | |
| Ordner in seiner obersten angehefteten App öffnen (Öffnen mit) | | Doppelklick mit `⌥` |
| Zurück / Vorwärts | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Eine Ebene nach oben | `⌥↑` | `⌘↑` |
| Umbenennen | `F2` | |
| Ausschneiden / Kopieren / Einfügen | | `⌘X` / `⌘C` / `⌘V` |
| Ausstehendes Ausschneiden abbrechen | `Esc` | `Esc` |
| Als Pfad kopieren | | `⌥⌘C` |
| Rückgängig / Wiederholen | | `⌘Z` / `⇧⌘Z` |
| In den Papierkorb löschen | `Delete (⌦)` | `⌘⌫` |
| Endgültig löschen | `⇧Delete` | `⌥⌘⌫` |
| Papierkorb leeren | | `⇧⌘⌫` |
| Neuer Ordner / Neue Textdatei | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Adressleiste bearbeiten | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Suchen | `F3` | `⌘F` |
| Aktualisieren | `F5` | `⌘R` |
| Eigenschaften | `⌥Enter` | `⌘I` |
| Vollständiges Kontextmenü | `⇧F10` | Rechtsklick mit `⌥` |
| Vorschaufenster | `⌥P` | `⌥⌘P` |
| Detailbereich | `⌥⇧P` | `⇧⌥⌘P` |
| Zweispaltige Ansicht / Fokus wechseln | `F6` | `⌥⌘2` |
| Übersicht (Quick Look) | | `Space`, `⌘Y` |
| Layout wechseln (1…8) / Zoom | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Mit Server verbinden | | `⌘K` |
| Erstes / letztes Element | `Home` / `End` | |
| Neuer Tab / wieder öffnen / duplizieren / Tab schließen | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Dieser Mac / Start / Ausgeblendete Elemente | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Editionen

Arbor erstellt aus derselben Codebasis zwei Editionen:

| | Direkter Download (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Vertrieb** | GitHub Releases (notarisiert), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (kostenlos) · [Öffentliche TestFlight-Beta](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | Nein (nutzt die üblichen macOS-Ordnerberechtigungen / Festplattenvollzugriff) | Ja (fragt beim ersten Öffnen eines Ordners und merkt sich den Zugriff über ein sicherheitsbezogenes Lesezeichen) |
| **Updates** | Automatische Updates über Sparkle | App Store |
| **Als Standard-Ordneransicht festlegbar** | Ja | Nein (Einschränkung der Sandbox) |

---

## Aus dem Quellcode erstellen

**Voraussetzungen:** macOS 14+, Xcode 16+ und [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

In einem bestimmten Ordner oder einer bestimmten Sprache starten:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Architektur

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

## Lizenz

Arbor ist Open-Source-Software und wird unter der [MIT-Lizenz](../../LICENSE) veröffentlicht.
