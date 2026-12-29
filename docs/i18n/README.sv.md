<div align="center">

# Arbor

**Utforskaren från Windows – byggd helt nativt för macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · **Svenska** · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Riktig Klipp ut & Klistra in (`⌘X` / `⌘V`) · `Enter` för att öppna · `F2` för att byta namn · Adressfält med direktinmatning · Inbyggd 7z/ZIP/TAR-hanterare · Dubbelpanel · Papperskorgen & Finder-taggar · 20 språk · Nativ AppKit-snabbhet

<br/>

**[Ladda ned senaste versionen](https://github.com/iebb/arbor/releases/latest)** · **[Webbplats](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Offentlig beta på TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Arbor i vyn Detaljerad lista med informationsfönstret](../screenshots/details-en.png)

</div>

---

## Varför Arbor?

Att byta från Windows till macOS innebär ofta att man måste lära om årtionden av inövade vanor kring filhantering. **Arbor** tar med hela arbetsflödet från Utforskaren i Windows 11 till Mac – skrivet från grunden i **Swift och AppKit** (ingen Electron, inga webbvyer) så att det förblir snabbt, lätt och nativt, med macOS-flikar, Överblick, dra och släpp med Finder och mörkt läge.

- **Välbekanta reflexer:** `⌘X` / `⌘V` klipper verkligen ut och flyttar filer (urklippta objekt visas nedtonade och `Esc` avbryter), `Enter` öppnar, `F2` byter namn (markerar bara själva namnet utan filnamnstillägg) och `Backspace` går tillbaka.
- **Hela Utforskarens layout:** Mappträd till vänster, klickbart sökvägsfält med direktinmatning av sökväg och `cmd`/`zsh`, valfri menyrad i fönstret, Dubbelpanel (`⌥⌘2`), 8 layouter (ikoner, lista, detaljerad lista, innehåll), grupper som kan fällas ihop, förhandsgransknings- och informationsfönster samt statusfält.
- **Inbyggda arkiv och kraftfulla verktyg:** Komprimera och extrahera `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` och `.tar` med en dialogruta **Lägg till i arkiv** i 7-Zip-stil, dubbelklicka på arkiv för att bläddra i dem som mappar, en dynamisk **Nytt ▸**-meny och **Egenskaper** med flera flikar (redigerbart filnamn, EXIF, SHA-256/MD5-kontrollsummor, POSIX-behörigheter).
- **20 språk:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska och العربية – kan bytas i Inställningar och använder samma ordval som Utforskaren i Windows 11.

---

## Skärmbilder

| Stora ikoner och informationsfönster (mörkt läge) | Mappalternativ (Inställningar) |
| :---: | :---: |
| ![Arbor i mörkt läge med foton](../screenshots/photos-dark-en.png) | ![Mappalternativ i Arbor](../screenshots/settings-en.png) |

| Grupper som kan fällas ihop | Dialogrutan Egenskaper |
| :---: | :---: |
| ![Grupper som kan fällas ihop i Arbor](../screenshots/grouped-en.png) | ![Egenskaper i Arbor](../screenshots/properties-en.png) |

<div align="center">

![Vyn Den här Macen i Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Skärmbilder på förenklad kinesiska</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Funktioner

### Fönster och navigering
- **Nativa macOS-flikar och Dubbelpanel** – `⌘T`, `+` i flikfältet, `⇧⌘T` Öppna stängd flik igen, Duplicera flik, Stäng andra flikar eller **mittenklicka** på valfri mapp; stäng av flikar i Inställningar om du föredrar ett fönster per mapp. Dela valfritt fönster sida vid sida med `⌥⌘2` (`F6` flyttar fokus), eller slå på den klassiska **menyraden i fönstret** under namnlisten.
- **Sökvägsfält med direktinmatning** – Knapparna Tillbaka, Framåt, Upp och Uppdatera; klickbara sökvägssegment med undermappsmenyer; automatisk `«`-meny när sökvägen inte får plats; högerklicka på Tillbaka/Framåt för historik. Klicka på ett tomt område (eller tryck `⌘L` / `⌥D` / `F4`) för att skriva sökvägar med automatisk komplettering av mappar (`~`, relativa sökvägar, sökvägar inom citattecken, `This Mac`, `Trash`, `\\server\share`, `smb://…`) eller kör `cmd` / `zsh` för att öppna Terminal i den aktuella mappen.
- **Sökning och filter med Spotlight** – Söker i den aktuella mappen och dess undermappar medan du skriver med hjälp av Spotlight (`MDQuery`), med automatisk reserv i filsystemet för oindexerade volymer, dolda objekt och ZIP-arkiv. Stöder jokertecken (`*.pdf`, `IMG_????.jpg`) och filtersyntax (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Navigeringsfönster och Papperskorgen** – Startsida, iCloud Drive, fästa mappar i Snabbåtkomst, ofta använda mappar, Den här Macen › enheter › mappar och **Papperskorgen** (bläddra bland borttagna objekt, **Lägg tillbaka** till ursprungsmappen, dra och släpp till papperskorgen och **Töm papperskorgen…**).
- **Kommandofält och statusfält** – `New ▾` · Klipp ut · Kopiera · Klistra in · Byt namn · Dela · Ta bort · `Sort ▾` · `View ▾` · `⋯` · Förhandsvisning · Information, plus aktuellt antal objekt, antal/storlek för markeringen och snabbknappar för Detaljerad lista / Stora ikoner.

### Vyer och fönster
- **Alla 8 layouter från Utforskaren** (`⌃⇧1`…`8`, mjuk zoom med `⌘+` / `⌘−`) – Extra stora ikoner, Stora ikoner, Medelstora ikoner och Små ikoner, Lista, **Detaljerad lista**, Paneler och **Innehåll**. Varje mapp kommer ihåg sin egen layout, sortering och gruppering.
- **Detaljerad lista och tomma ytor** – Namn (med nativa **färgprickar för Finder-taggar**), Senast ändrad, Typ, Storlek (i kB, som i Utforskaren), Taggar, Skapad och Mapp (i sökresultat). Naturlig sortering (`file2` före `file10`), mappar grupperade först, kolumner som kan visas/döljas och flyttas genom att dra, samt *Anpassa alla kolumner*. Att klicka, högerklicka eller dra en markeringsram bortom den sista kolumnen fungerar som ett klick på tom yta i mappen, precis som i Utforskaren.
- **Grupper som kan fällas ihop** – Gruppera efter Namn, Senast ändrad (*I dag*, *I går*, *Förra veckan*…), Typ eller Storlek (*Pytteliten*, *Liten*, *Medelstor*…). Klicka på en grupprubrik för att fälla ihop/expandera den, eller högerklicka för att fälla ihop/expandera alla grupper.
- **Förhandsgranskningsfönster (`⌥P`) och informationsfönster (`⌥⇧P`)** – Förhandsgranskning med Överblick, eller ett informationsfönster i Windows 11-stil med stora miniatyrer, filtyp, exakt storlek i byte, aktuell mappstorlek och antal objekt, Finder-taggar, bild- och videodimensioner, ljud- och videolängd, antal sidor i PDF, datum och plats.
- **Den här Macen** – Snabb översikt över användarmappar, anslutna enheter med rundade kapacitetsstaplar, anslutna nätverksplatser och Favoriter.

### Filåtgärder och arkiv
- **Äkta Klipp ut, Kopiera och Klistra in** – Fungerar med Finder via systemets urklipp; urklippta objekt visas nedtonade tills de klistras in (tryck `Esc` för att avbryta). Stöder **Klistra in alias** och namngivningen `name - Copy.ext` när du klistrar in i samma mapp.
- **Smart konflikthantering och sammanslagning av mappar** – Ersätt, Hoppa över eller Behåll båda med *Gör så här för alla aktuella objekt*. Befintliga mappar kan slås samman (frågar bara en gång på översta nivån; undermappar slås samman utan fråga och du tillfrågas bara om filer som krockar).
- **Dra och släpp** – Inom samma volym flyttas objekt, mellan volymer kopieras de; håll ned `⌥` för att kopiera eller `⌘` för att flytta. Fungerar inom Arbor, mellan flikar och paneler, till Papperskorgen i sidofältet och med Finder.
- **Tjänster från installerade appar** – Högerklicksmenyn har en undermeny **Tjänster ▸** med de filtjänster och snabbåtgärder från Automator som installerade appar och dina egna arbetsflöden erbjuder för markeringen (jämförelseverktyg, terminaler, arkivprogram…), inklusive sådana som Apple begränsar till Finder, eftersom Arbor ersätter Finder. Tjänster som stängts av i Systeminställningar › Tangentbord › Kortkommandon › Tjänster döljs, och nyinstallerade visas inom 30 sekunder. Finder-tillägg (som menyerna från Dropbox eller OneDrive) körs bara i Finder och kan därför inte visas. Välj menylayout under Mappalternativ › Visa: en fullständig meny med Tjänster grupperade (standard), en fullständig meny med Tjänster listade en och en, eller Windows 11:s korta meny med **Visa fler alternativ**. `⌥`-högerklick eller `⇧F10` öppnar alltid den fullständiga menyn.
- **Byt namn direkt och flera åt gången** – `F2` eller ett långsamt andra klick markerar bara namnet utan filnamnstillägg. Markera flera objekt och byt namn på ett av dem för att skapa `Holiday (1).jpg`, `Holiday (2).jpg`… Varnar innan ett synligt filnamnstillägg ändras.
- **Smart `New ▸`-meny (Nytt)** – Alltid tillgängliga mallar för text, Markdown, RTF, skalskript och ZIP-arkiv, plus automatiskt identifierade mallar för Word, Excel, PowerPoint, LibreOffice och WPS som bara visas när programmen är installerade, samt egna mallar i `~/Library/Application Support/Arbor/Templates/`.
- **Inbyggd arkivhanterare för 7z, ZIP och TAR** – Dubbelklicka på `.zip`-, `.7z`-, `.tar.gz`-, `.tar.bz2`-, `.tar.xz`- eller `.tar`-arkiv för att bläddra i dem som mappar, med Överblick via mellanslag och extrahering av enskilda poster. Komprimera med snabbformat eller dialogrutan **Lägg till i arkiv…** i 7-Zip-stil (komprimeringsnivå, LZMA2/PPMd, solida arkiv, delade volymer, uteslutning av metadata och lösenordsskydd – AES-256 när 7-Zip är installerat).
- **Öppna med för filer och mappar** – Högerklicka på en fil, en mapp, en blandning av båda eller på en tom yta i en mapp för **Öppna med ▸**. Menyn listar de appar som meddelat macOS att de kan öppna alla markerade objekt, med macOS standardapp först för filer. **Välj en annan app…** öppnar en väljare som listar alla installerade appar under Fästa, Föreslagna och Andra appar, med sökfunktion. Appen du öppnar därifrån fästs överst i Öppna med för den filtypen (mappar har en egen lista) tills du lossar den, och vilken app som helst kan döljas från listan. För filer av en och samma typ kan väljaren också göra en app till standardapp i macOS (**Använd alltid den här appen för att öppna .ext-filer**) och sedan **Ta bort standard** igen, vilket återgår till den app som macOS använde innan Arbor ändrade det. Egenskaper visar **Öppnas med … Ändra…**, som öppnar samma väljare. Arbor har ingen inbyggd kunskap om någon app, så en nyinstallerad redigerare eller IDE dyker upp så snart macOS känner till den.
- **Finder-taggar och Egenskaper med flera flikar** – Tilldela färgtaggar i macOS (`Red`…`Gray` eller egna taggar) från högerklicksmenyn **Taggar ▸**, se färgprickar i alla layouter och filtrera med `tag:` i sökningen. **Egenskaper** (`⌥Return` / `⌘I`) har ett redigerbart filnamnsfält i full bredd samt flikarna **Allmänt**, **Information** (EXIF + SHA-256/MD5-kontrollsummor vid behov) och **Behörigheter** för POSIX som tillämpas direkt.
- **Säker borttagning, Papperskorgen och fullständig Ångra/Gör om** – `Delete` / `⌘⌫` flyttar till papperskorgen; `⇧Delete` / `⌥⌘⌫` tar bort permanent efter bekräftelse; `⇧⌘⌫` tömmer papperskorgen. `⌘Z` / `⇧⌘Z` fungerar i hela appen och ångrar och gör om kopiering, flytt, namnbyte, borttagning, ny mapp/fil och komprimering.

### Nätverk, snabbkommando och Mappalternativ
- **Nätverksresurser** – Anslut till server (`⌘K`) och Anslut nätverksenhet för SMB, NFS, WebDAV och FTP (`\\server\share` eller `smb://server/share`), med valfri återanslutning vid start.
- **Öppna varifrån som helst** – Valfritt globalt snabbkommando (t.ex. `⌥⌘E`, som `Win+E`) och *Öppna Arbor vid inloggning*.
- **Mappalternativ (`⌘,`)** – Utforskarens dialogruta med 3 flikar (*Allmänt*, *Visa*, *Sök*) med OK / Avbryt / Verkställ och Återställ standardinställningar: startplats, enkelklick för att öppna (med understrykning när pekaren hålls över), kryssrutor för objekt, kompakt vy, dölj filnamnstillägg för kända filtyper, dolda filer och skyddade operativsystemfiler, återställ föregående fönster vid start, beteende för Backspace, skriv för att söka med mera.
- **Fönsterknappar i Windows-stil (valfritt)** – Under Mappalternativ › Visa kan trafikljusen bytas mot Windows 11:s knappar Minimera, Maximera / Återställ nedåt och Stäng till höger i namnlisten, där Stäng blir röd när pekaren hålls över. Avstängt som standard.
- **Välkomstsida vid första starten** – På en enda sida väljer du fönsterknappar i Mac- eller Windows-stil, fullständig eller kort högerklicksmeny och om filnamnstillägg ska visas, plus **Använd Arbor i stället för Finder** och **Öppna Arbor vid inloggning**. Visa den igen via Hjälp › **Visa välkomstsidan igen**.
- **Använd Arbor i stället för Finder** – Mappalternativ › Allmänt › **Gör Arbor till standard** skickar andra appars **Visa i Finder** och liknande kommandon (från redigerare, webbläsares hämtningar med mera) till Arbor och ber macOS att även öppna mappar med Arbor. Nyare versioner av macOS använder fortfarande Finder för mappar som öppnas från skrivbordet, Dock och vissa appar, och dialogrutan visar vad som faktiskt trädde i kraft. **Återställ Finder** ångrar ändringen. (Inte tillgängligt i App Store-utgåvan.)

---

## Kortkommandon

Utforskarens kortkommandon fungerar tillsammans med de vanliga Mac-kortkommandona (på ett Mac-tangentbord är Alt `⌥`):

| Åtgärd | Utforskaren | Mac |
| --- | --- | --- |
| Öppna markerat objekt | `Enter` | `⌘↓` |
| Öppna mapp i ny flik | Mittenklick | |
| Öppna mapp i den översta fästa appen (Öppna med) | | `⌥`-dubbelklick |
| Tillbaka / Framåt | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Upp en nivå | `⌥↑` | `⌘↑` |
| Byt namn | `F2` | |
| Klipp ut / Kopiera / Klistra in | | `⌘X` / `⌘C` / `⌘V` |
| Avbryt väntande Klipp ut | `Esc` | `Esc` |
| Kopiera som sökväg | | `⌥⌘C` |
| Ångra / Gör om | | `⌘Z` / `⇧⌘Z` |
| Flytta till papperskorgen | `Delete (⌦)` | `⌘⌫` |
| Ta bort permanent | `⇧Delete` | `⌥⌘⌫` |
| Töm papperskorgen | | `⇧⌘⌫` |
| Ny mapp / Nytt textdokument | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Redigera adressfältet | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Sök | `F3` | `⌘F` |
| Uppdatera | `F5` | `⌘R` |
| Egenskaper | `⌥Enter` | `⌘I` |
| Fullständig högerklicksmeny | `⇧F10` | `⌥`-högerklick |
| Förhandsgranskningsfönster | `⌥P` | `⌥⌘P` |
| Informationsfönster | `⌥⇧P` | `⇧⌥⌘P` |
| Dubbelpanel / byt fokus mellan paneler | `F6` | `⌥⌘2` |
| Överblick | | `Space`, `⌘Y` |
| Byt layout (1…8) / zooma | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Anslut till server | | `⌘K` |
| Första / sista objektet | `Home` / `End` | |
| Ny / öppna igen / duplicera / stäng flik | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Den här Macen / Startsida / Dolda objekt | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Utgåvor

Arbor byggs i två utgåvor från samma kodbas:

| | Direkt nedladdning (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distribution** | GitHub Releases (notariserad), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (gratis) · [Offentlig beta på TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandlåda** | Nej (använder macOS vanliga mappbehörigheter / Fullständig skivåtkomst) | Ja (frågar första gången du öppnar en mapp och behåller åtkomsten via ett säkerhetsavgränsat bokmärke) |
| **Uppdateringar** | Automatiska uppdateringar via Sparkle | App Store |
| **Kan bli standardprogram för mappar** | Ja | Nej (begränsning i sandlådan) |

---

## Bygga från källkod

**Krav:** macOS 14+, Xcode 16+ och [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Starta i en viss mapp eller på ett visst språk:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Arkitektur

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

## Licens

Arbor är programvara med öppen källkod som släpps under [MIT-licensen](../../LICENSE).
