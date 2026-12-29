<div align="center">

# Arbor

**L'esperienza di Esplora file di Windows, realizzata in modo nativo per macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · **Italiano** · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Vero Taglia e Incolla (`⌘X` / `⌘V`) · `Enter` per aprire · `F2` per rinominare · Barra degli indirizzi con digitazione diretta · Gestore 7z/ZIP/TAR integrato · Modalità Doppio riquadro · Cestino e tag del Finder · 20 lingue · Velocità nativa AppKit

<br/>

**[Scarica l'ultima versione](https://github.com/iebb/arbor/releases/latest)** · **[Sito web](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Beta pubblica TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Vista Dettagli di Arbor con il riquadro dettagli](../screenshots/details-en.png)

</div>

---

## Perché Arbor?

Passare da Windows a macOS spesso significa dover reimparare abitudini di gestione dei file consolidate in decenni. **Arbor** porta su Mac l'intero flusso di lavoro di Esplora file di Windows 11: è scritto da zero in **Swift e AppKit** (niente Electron, niente web view), quindi resta veloce, leggero e nativo, con i pannelli di macOS, Quick Look, il trascinamento da e verso il Finder e la modalità scura.

- **Abitudini familiari:** `⌘X` / `⌘V` tagliano e spostano davvero i file (con gli elementi tagliati attenuati e `Esc` per annullare), `Enter` apre, `F2` rinomina (selezionando solo il nome senza estensione) e `Backspace` torna indietro.
- **Layout completo di Esplora file:** albero delle cartelle a sinistra, barra del percorso cliccabile con inserimento diretto del percorso e dei comandi `cmd`/`zsh`, barra dei menu facoltativa nella finestra, modalità Doppio riquadro (`⌥⌘2`), 8 layout tra icone, elenco, dettagli e contenuto, gruppi comprimibili, riquadri di anteprima e dettagli, e barra di stato.
- **Archivi e strumenti avanzati integrati:** compressione ed estrazione di `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` e `.tar` con una finestra **Aggiungi all’archivio** in stile 7-Zip, doppio clic sugli archivi per sfogliarli come cartelle, menu **Nuovo ▸** dinamico e finestra **Proprietà** a più schede (nome file modificabile, EXIF, checksum SHA-256/MD5, permessi POSIX).
- **20 lingue:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska e العربية — selezionabili nelle Impostazioni, con la terminologia originale di Esplora file di Windows 11.

---

## Screenshot

| Icone grandi e riquadro dettagli (modalità scura) | Opzioni cartella (Impostazioni) |
| :---: | :---: |
| ![Foto in modalità scura in Arbor](../screenshots/photos-dark-en.png) | ![Opzioni cartella di Arbor](../screenshots/settings-en.png) |

| Gruppi comprimibili | Finestra Proprietà |
| :---: | :---: |
| ![Gruppi comprimibili in Arbor](../screenshots/grouped-en.png) | ![Proprietà in Arbor](../screenshots/properties-en.png) |

<div align="center">

![Vista Questo Mac di Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Screenshot in cinese semplificato</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Funzionalità

### Finestre e navigazione
- **Pannelli nativi di macOS e modalità Doppio riquadro** — `⌘T`, il pulsante `+` della barra dei pannelli, `⇧⌘T` Riapri pannello chiuso, Duplica pannello, Chiudi altri pannelli, oppure **clic con il tasto centrale** su qualsiasi cartella; se preferisci finestre con una sola cartella, puoi disattivare i pannelli nelle Impostazioni. Dividi qualsiasi finestra in due affiancate con `⌥⌘2` (`F6` sposta lo stato attivo), oppure attiva la classica **barra dei menu nella finestra**, facoltativa, sotto la barra del titolo.
- **Barra degli indirizzi a percorso con digitazione diretta** — pulsanti Indietro, Avanti, Su e Aggiorna; segmenti del percorso cliccabili con menu a discesa delle sottocartelle; menu di overflow `«` automatico; clic destro su Indietro/Avanti per la cronologia. Fai clic su uno spazio vuoto (o premi `⌘L` / `⌥D` / `F4`) per digitare percorsi con completamento automatico delle cartelle (`~`, percorsi relativi, percorsi tra virgolette, `This Mac`, `Trash`, `\\server\share`, `smb://…`) oppure esegui `cmd` / `zsh` per aprire il Terminale nella cartella corrente.
- **Ricerca e filtri basati su Spotlight** — cerca nella cartella corrente e nelle sottocartelle mentre digiti tramite Spotlight (`MDQuery`), con ripiego automatico sul file system per volumi non indicizzati, elementi nascosti e archivi ZIP. Supporta caratteri jolly (`*.pdf`, `IMG_????.jpg`) e sintassi di filtro (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Riquadro di spostamento e Cestino** — Home, iCloud Drive, cartelle fissate in Accesso rapido, cartelle usate di frequente, Questo Mac › unità › cartelle e **Cestino** (sfoglia gli elementi eliminati, **Ripristina** nella cartella originale, trascina nel Cestino e **Svuota Cestino…**).
- **Barra dei comandi e barra di stato** — `Nuovo ▾` · Taglia · Copia · Incolla · Rinomina · Condividi · Elimina · `Ordina ▾` · `Visualizza ▾` · `⋯` · Anteprima · Dettagli, più il conteggio degli elementi in tempo reale, numero e dimensione della selezione, e interruttori rapidi Dettagli / Icone grandi.

### Visualizzazioni e riquadri
- **Tutti gli 8 layout di Esplora file** (`⌃⇧1`…`8`, zoom fluido con `⌘+` / `⌘−`) — Icone molto grandi, grandi, medie e piccole, Elenco, **Dettagli**, Riquadri e **Contenuto**. Ogni cartella ricorda il proprio layout, ordinamento e raggruppamento.
- **Vista Dettagli e comportamento dello spazio vuoto** — Nome (con i **pallini colorati dei tag del Finder** nativi), Ultima modifica, Tipo, Dimensione (in KB, come in Esplora file), Tag, Data creazione e Cartella (nei risultati di ricerca). Ordinamento naturale (`file2` prima di `file10`), cartelle raggruppate in cima, colonne mostrabili/nascondibili e riordinabili per trascinamento, e *Adatta tutte le colonne*. Clic, clic destro o selezione a riquadro oltre l'ultima colonna agiscono come sullo spazio vuoto della cartella, proprio come in Esplora file di Windows.
- **Gruppi comprimibili** — Raggruppa per Nome, Ultima modifica (*Oggi*, *Ieri*, *Settimana scorsa*…), Tipo o Dimensione (*Minuscolo*, *Piccolo*, *Medio*…). Fai clic sull'intestazione di un gruppo per comprimerlo o espanderlo, oppure clic destro per comprimere o espandere tutti i gruppi.
- **Riquadro di anteprima (`⌥P`) e riquadro dettagli (`⌥⇧P`)** — riquadro di anteprima con Quick Look, oppure riquadro dettagli in stile Windows 11 con miniature grandi, tipo di file, dimensione esatta in byte, dimensione e numero di elementi della cartella calcolati in tempo reale, tag del Finder, dimensioni di immagini e video, durata di audio e video, numero di pagine dei PDF, date e percorso.
- **Questo Mac** — panoramica rapida delle cartelle utente, delle unità montate con barre di capacità arrotondate, dei percorsi di rete connessi e dei Preferiti.

### Operazioni sui file e archivi
- **Vero Taglia, Copia e Incolla** — funziona con il Finder tramite gli appunti di sistema; gli elementi tagliati restano attenuati finché non vengono incollati (premi `Esc` per annullare). Supporta **Incolla alias** e la denominazione `nome - Copia.ext` quando si incolla nella stessa cartella.
- **Gestione intelligente dei conflitti e unione di cartelle** — Sostituisci, Ignora o Mantieni entrambi, con *Esegui questa operazione per tutti gli elementi correnti*. Le cartelle esistenti possono essere unite (la domanda viene posta una sola volta al livello superiore; le cartelle annidate si uniscono senza chiedere e viene chiesto solo per i file in conflitto).
- **Trascinamento** — sullo stesso volume sposta, su un volume diverso copia; tieni premuto `⌥` per copiare o `⌘` per spostare. Funziona all'interno di Arbor, tra pannelli e riquadri, sul Cestino nella barra laterale e con il Finder.
- **Servizi dalle app installate** — il menu contestuale contiene un sottomenu **Servizi ▸** con i servizi per i file e le Azioni rapide di Automator che le app installate e i tuoi flussi di lavoro offrono per la selezione (strumenti di confronto, terminali, compressori…), compresi quelli che Apple limita al Finder, dato che Arbor ne prende il posto. I servizi disattivati in Impostazioni di Sistema › Tastiera › Abbreviazioni da tastiera › Servizi vengono nascosti, e quelli appena installati compaiono entro 30 secondi. Le estensioni del Finder (come i menu di Dropbox o OneDrive) funzionano solo all'interno del Finder, quindi non possono comparire. Scegli il layout del menu in Opzioni cartella › Visualizza: un menu completo con i servizi raggruppati (predefinito), un menu completo con i servizi elencati uno per uno, oppure il menu breve di Windows 11 con **Mostra altre opzioni**. `⌥`-clic destro o `⇧F10` apre sempre il menu completo.
- **Ridenominazione diretta e in blocco** — `F2` o un secondo clic lento seleziona solo il nome senza estensione. Seleziona più elementi e rinominane uno per generare `Holiday (1).jpg`, `Holiday (2).jpg`… Avvisa prima di modificare un'estensione visibile.
- **Menu `Nuovo ▸` intelligente** — modelli sempre disponibili per Testo, Markdown, Rich Text, Script di shell e Archivio ZIP, più modelli di Word, Excel, PowerPoint, LibreOffice e WPS rilevati automaticamente e mostrati solo se installati, e modelli personalizzati in `~/Library/Application Support/Arbor/Templates/`.
- **Gestore di archivi 7z, ZIP e TAR integrato** — fai doppio clic su archivi `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz` o `.tar` per sfogliarli come cartelle, con Quick Look tramite la barra spaziatrice ed estrazione di singole voci. Comprimi con i formati rapidi o con la finestra **Aggiungi all’archivio…** in stile 7-Zip (livello di compressione, LZMA2/PPMd, archivi solidi, divisione in volumi, esclusione dei metadati e protezione con password — AES-256 quando 7-Zip è installato).
- **Apri con per file e cartelle** — fai clic destro su un file, una cartella, una selezione mista o lo spazio vuoto di una cartella per **Apri con ▸**. Elenca le app che dichiarano a macOS di poter aprire tutti gli elementi selezionati, con l'app predefinita di macOS in cima per i file. **Scegli un'altra app…** apre una finestra di selezione con tutte le app installate suddivise in Fissate, Suggerite e Altre app, con ricerca. L'app che apri da lì viene fissata in cima ad Apri con per quel tipo di file (le cartelle hanno un elenco proprio) finché non la sblocchi, e qualsiasi app può essere nascosta dall'elenco. Per file di un solo tipo, la finestra può anche impostare un'app come predefinita di macOS (**Usa sempre questa app per aprire i file .ext**) e poi **Rimuovi predefinita**, tornando all'app che macOS usava prima che Arbor la cambiasse. Proprietà mostra **Apri con … Cambia…**, che apre la stessa finestra di selezione. Arbor non ha conoscenze integrate di alcuna app, quindi un editor o un IDE appena installato compare non appena macOS lo riconosce.
- **Tag del Finder e Proprietà a più schede** — assegna i tag colorati di macOS (`Red`…`Gray` o tag personalizzati) dal menu contestuale **Tag ▸**, visualizza i pallini colorati in tutti i layout e filtra con `tag:` nella ricerca. **Proprietà** (`⌥Return` / `⌘I`) offre un campo del nome file modificabile a tutta larghezza, **Generale**, **Dettagli** (EXIF + checksum SHA-256/MD5 calcolati su richiesta) e **Permessi** POSIX in tempo reale.
- **Eliminazione sicura, Cestino e Annulla/Ripeti completi** — `Delete` / `⌘⌫` sposta nel Cestino; `⇧Delete` / `⌥⌘⌫` elimina definitivamente dopo una conferma; `⇧⌘⌫` svuota il Cestino. `⌘Z` / `⇧⌘Z` a livello di app annullano e ripetono copia, spostamento, ridenominazione, eliminazione, creazione di cartelle/file e compressione.

### Rete, tasto di scelta rapida e Opzioni cartella
- **Condivisioni di rete** — Connessione al server (`⌘K`) e Connetti unità di rete per SMB, NFS, WebDAV e FTP (`\\server\share` o `smb://server/share`), con riconnessione facoltativa all'avvio.
- **Apri da qualsiasi punto** — tasto di scelta rapida globale facoltativo (ad es. `⌥⌘E`, come `Win+E`) e *Apri Arbor al login*.
- **Opzioni cartella (`⌘,`)** — la finestra a 3 schede di Esplora file (*Generale*, *Visualizza*, *Cerca*) con OK / Annulla / Applica e Ripristina predefinite: posizione iniziale, apertura con un clic (con sottolineatura al passaggio del mouse), caselle di controllo elementi, visualizzazione compatta, nascondi le estensioni per i tipi di file conosciuti, file nascosti e file protetti di sistema, ripristino delle finestre precedenti all'avvio, comportamento del tasto Backspace, digitazione nella casella di ricerca e altro.
- **Pulsanti della finestra in stile Windows (facoltativi)** — Opzioni cartella › Visualizza può sostituire i semafori con i pulsanti Riduci a icona, Ingrandisci / Ripristina giù e Chiudi di Windows 11 a destra della barra del titolo, con il Chiudi rosso al passaggio del mouse. Disattivati per impostazione predefinita.
- **Benvenuto al primo avvio** — Una sola pagina per scegliere i pulsanti della finestra in stile Mac o Windows, il menu contestuale completo o breve e se mostrare le estensioni dei file, oltre a **Usa Arbor al posto di Finder** e **Apri Arbor al login**. Per rivederla: Aiuto › **Mostra di nuovo il benvenuto**.
- **Usa Arbor al posto del Finder** — Opzioni cartella › Generale › **Imposta Arbor come predefinita** invia ad Arbor i comandi **Mostra nel Finder** e simili delle altre app (editor, download dei browser e così via), e chiede a macOS di aprire anche le cartelle con Arbor. Le versioni recenti di macOS continuano a usare il Finder per le cartelle aperte dalla Scrivania, dal Dock e da alcune app, e la finestra mostra cosa è stato applicato. **Ripristina Finder** annulla la modifica. (Non disponibile nell'edizione App Store.)

---

## Scorciatoie da tastiera

Le scorciatoie di Esplora file funzionano insieme a quelle standard del Mac (su una tastiera Mac, Alt è `⌥`):

| Azione | Esplora file | Mac |
| --- | --- | --- |
| Apri l'elemento selezionato | `Enter` | `⌘↓` |
| Apri la cartella in un nuovo pannello | Clic con il tasto centrale | |
| Apri la cartella con la prima app fissata (Apri con) | | `⌥`-doppio clic |
| Indietro / Avanti | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Livello superiore | `⌥↑` | `⌘↑` |
| Rinomina | `F2` | |
| Taglia / Copia / Incolla | | `⌘X` / `⌘C` / `⌘V` |
| Annulla un Taglia in sospeso | `Esc` | `Esc` |
| Copia come percorso | | `⌥⌘C` |
| Annulla / Ripeti | | `⌘Z` / `⇧⌘Z` |
| Sposta nel Cestino | `Delete (⌦)` | `⌘⌫` |
| Elimina definitivamente | `⇧Delete` | `⌥⌘⌫` |
| Svuota Cestino | | `⇧⌘⌫` |
| Nuova cartella / Nuovo file di testo | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Modifica la barra degli indirizzi | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Cerca | `F3` | `⌘F` |
| Aggiorna | `F5` | `⌘R` |
| Proprietà | `⌥Enter` | `⌘I` |
| Menu contestuale completo | `⇧F10` | `⌥`-clic destro |
| Riquadro di anteprima | `⌥P` | `⌥⌘P` |
| Riquadro dettagli | `⌥⇧P` | `⇧⌥⌘P` |
| Doppio riquadro / cambia riquadro attivo | `F6` | `⌥⌘2` |
| Quick Look | | `Space`, `⌘Y` |
| Cambia layout (1…8) / zoom | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Connessione al server | | `⌘K` |
| Primo / ultimo elemento | `Home` / `End` | |
| Nuovo / riapri / duplica / chiudi pannello | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Questo Mac / Home / Elementi nascosti | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Edizioni

Arbor viene compilato in due edizioni dallo stesso codice sorgente:

| | Download diretto (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distribuzione** | GitHub Releases (notarizzato), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (gratuito) · [Beta pubblica TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | No (usa i normali permessi delle cartelle di macOS / Accesso completo al disco) | Sì (chiede il permesso alla prima apertura di una cartella e lo conserva tramite un segnalibro security-scoped) |
| **Aggiornamenti** | Aggiornamenti automatici con Sparkle | App Store |
| **Impostabile come visualizzatore di cartelle predefinito** | Sì | No (limitazione della sandbox) |

---

## Compilare dal codice sorgente

**Requisiti:** macOS 14+, Xcode 16+ e [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Avvio in una cartella o in una lingua specifica:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Architettura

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

## Licenza

Arbor è software open source distribuito con [licenza MIT](../../LICENSE).
