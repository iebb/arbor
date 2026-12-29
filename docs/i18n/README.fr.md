<div align="center">

# Arbor

**L’expérience de l’Explorateur de fichiers de Windows, conçue nativement pour macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · **Français** · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Vrai couper-coller (`⌘X` / `⌘V`) · `Enter` pour ouvrir · `F2` pour renommer · Barre d’adresse à saisie directe · Gestionnaire d’archives 7z/ZIP/TAR intégré · Mode double volet · Corbeille et tags du Finder · 20 langues · Rapidité native d’AppKit

<br/>

**[Télécharger la dernière version](https://github.com/iebb/arbor/releases/latest)** · **[Site web](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Bêta publique TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Affichage Détails d’Arbor avec le volet des détails](../screenshots/details-en.png)

</div>

---

## Pourquoi Arbor ?

Passer de Windows à macOS oblige souvent à réapprendre des décennies d’automatismes dans la gestion des fichiers. **Arbor** apporte sur Mac tout le fonctionnement de l’Explorateur de fichiers de Windows 11 — écrit de zéro en **Swift et AppKit** (sans Electron ni vues web) pour rester rapide, léger et natif, avec les onglets de macOS, Coup d’œil, le glisser-déposer avec le Finder et le mode sombre.

- **Vos automatismes habituels :** `⌘X` / `⌘V` coupe et déplace réellement les fichiers (les éléments coupés sont estompés et `Esc` annule), `Enter` ouvre, `F2` renomme (en ne sélectionnant que le nom sans l’extension) et `Backspace` revient en arrière.
- **Toute la disposition de l’Explorateur :** arborescence des dossiers à gauche, barre d’adresse cliquable avec saisie directe de chemins et de `cmd`/`zsh`, barre de menus facultative dans la fenêtre, mode double volet (`⌥⌘2`), 8 dispositions (icônes, liste, détails, contenu), groupes réductibles, volets de visualisation et des détails, et barre d’état.
- **Archives et outils avancés intégrés :** compressez et extrayez les fichiers `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` et `.tar` grâce à une boîte de dialogue **Ajouter à l’archive** inspirée de 7-Zip, double-cliquez sur une archive pour la parcourir comme un dossier, profitez d’un menu **Nouveau ▸** dynamique et de **Propriétés** à plusieurs onglets (nom de fichier modifiable, EXIF, sommes de contrôle SHA-256/MD5, autorisations POSIX).
- **20 langues :** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska et العربية — à choisir dans les réglages, avec la terminologie authentique de l’Explorateur de fichiers de Windows 11.

---

## Captures d’écran

| Grandes icônes et volet des détails (mode sombre) | Options des dossiers (réglages) |
| :---: | :---: |
| ![Photos dans Arbor en mode sombre](../screenshots/photos-dark-en.png) | ![Options des dossiers d’Arbor](../screenshots/settings-en.png) |

| Groupes réductibles | Boîte de dialogue Propriétés |
| :---: | :---: |
| ![Groupes réductibles d’Arbor](../screenshots/grouped-en.png) | ![Propriétés d’Arbor](../screenshots/properties-en.png) |

<div align="center">

![Affichage Ce Mac d’Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Captures d’écran en chinois simplifié</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Fonctionnalités

### Fenêtre et navigation
- **Onglets macOS natifs et mode double volet** — `⌘T`, le bouton `+` de la barre d’onglets, `⇧⌘T` Rouvrir l’onglet fermé, Dupliquer l’onglet, Fermer les autres onglets, ou un **clic du milieu** sur n’importe quel dossier ; désactivez les onglets dans les réglages si vous préférez des fenêtres à dossier unique. Scindez n’importe quelle fenêtre en deux volets côte à côte avec `⌥⌘2` (`F6` change de volet actif), ou activez la **barre de menus classique dans la fenêtre**, sous la barre de titre.
- **Barre d’adresse à saisie directe** — Boutons Précédent, Suivant, Monter et Actualiser ; segments de chemin cliquables avec menus déroulants des sous-dossiers ; menu de débordement `«` automatique ; clic droit sur Précédent/Suivant pour l’historique. Cliquez dans une zone vide (ou appuyez sur `⌘L` / `⌥D` / `F4`) pour saisir un chemin avec saisie semi-automatique des dossiers (`~`, chemins relatifs, chemins entre guillemets, `This Mac`, `Trash`, `\\server\share`, `smb://…`), ou tapez `cmd` / `zsh` pour ouvrir Terminal dans le dossier actuel.
- **Recherche et filtres basés sur Spotlight** — Recherche dans le dossier actuel et ses sous-dossiers pendant la saisie via Spotlight (`MDQuery`), avec repli automatique sur le système de fichiers pour les volumes non indexés, les éléments masqués et les archives ZIP. Prend en charge les caractères génériques (`*.pdf`, `IMG_????.jpg`) et une syntaxe de filtres (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Volet de navigation et Corbeille** — Accueil, iCloud Drive, dossiers épinglés dans l’Accès rapide, dossiers fréquents, Ce Mac › lecteurs › dossiers, et **Corbeille** (parcourez les éléments supprimés, **Remettre** dans le dossier d’origine, glisser-déposer vers la Corbeille et **Vider la Corbeille…**).
- **Barre de commandes et barre d’état** — `Nouveau ▾` · Couper · Copier · Coller · Renommer · Partager · Supprimer · `Trier ▾` · `Affichage ▾` · `⋯` · Aperçu · Détails, ainsi que le nombre d’éléments en direct, le nombre et la taille de la sélection, et des boutons rapides Détails / Grandes icônes.

### Affichages et volets
- **Les 8 dispositions de l’Explorateur** (`⌃⇧1`…`8`, zoom fluide avec `⌘+` / `⌘−`) — Très grandes icônes, Grandes icônes, Icônes moyennes, Petites icônes, Liste, **Détails**, Mosaïques et **Contenu**. Chaque dossier mémorise sa propre disposition, son ordre de tri et son regroupement.
- **Affichage Détails et zone vide comme sous Windows** — Nom (avec les **pastilles de couleur des tags du Finder**), Modifié le, Type, Taille (en Ko, comme dans l’Explorateur), Tags, Date de création et Dossier (dans les résultats de recherche). Tri naturel (`file2` avant `file10`), dossiers en premier, colonnes affichables ou masquables, réorganisation par glisser-déposer et *Ajuster la taille de toutes les colonnes*. Un clic, un clic droit ou une sélection au lasso au-delà de la dernière colonne agit sur la zone vide du dossier, exactement comme dans l’Explorateur Windows.
- **Groupes réductibles** — Regroupez par Nom, Modifié le (*Aujourd’hui*, *Hier*, *La semaine dernière*…), Type ou Taille (*Minuscule*, *Petit*, *Moyen*…). Cliquez sur un en-tête de groupe pour le réduire ou le développer, ou faites un clic droit pour tout réduire ou tout développer.
- **Volet de visualisation (`⌥P`) et volet des détails (`⌥⇧P`)** — Volet de visualisation Coup d’œil, ou volet des détails façon Windows 11 affichant de grandes miniatures, le type de fichier, la taille exacte en octets, la taille et le nombre d’éléments d’un dossier en direct, les tags du Finder, les dimensions des images et vidéos, la durée des fichiers audio et vidéo, le nombre de pages des PDF, les dates et l’emplacement.
- **Ce Mac** — Vue d’ensemble rapide des dossiers de l’utilisateur, des lecteurs montés avec leurs barres de capacité arrondies, des emplacements réseau connectés et des favoris.

### Opérations sur les fichiers et archives
- **Vrai couper, copier et coller** — Fonctionne avec le Finder via le presse-papiers du système ; les éléments coupés restent estompés jusqu’au collage (appuyez sur `Esc` pour annuler). Prend en charge **Coller l’alias** et le nommage `name - Copy.ext` lors d’un collage au même endroit.
- **Gestion intelligente des conflits et fusion de dossiers** — Remplacer, Ignorer ou Conserver les deux, avec *Faire de même pour tous les éléments actuels*. Les dossiers existants peuvent être fusionnés (la question n’est posée qu’une fois, au niveau supérieur ; les sous-dossiers fusionnent sans rien demander et seuls les fichiers en conflit déclenchent une question).
- **Glisser-déposer** — Déplacement sur un même volume, copie entre volumes différents ; maintenez `⌥` pour copier ou `⌘` pour déplacer. Fonctionne dans Arbor, entre onglets et volets, sur la Corbeille de la barre latérale et avec le Finder.
- **Services des apps installées** — Le menu contextuel comporte un sous-menu **Services ▸** regroupant les services de fichiers et les actions rapides Automator que les apps installées et vos propres flux de travail proposent pour la sélection (outils de comparaison, terminaux, archiveurs…), y compris ceux qu’Apple réserve au Finder, puisqu’Arbor remplace le Finder. Les services désactivés dans Réglages Système › Clavier › Raccourcis clavier › Services sont masqués, et ceux nouvellement installés apparaissent en moins de 30 secondes. Les extensions du Finder (comme les menus de Dropbox ou OneDrive) ne fonctionnent que dans le Finder et ne peuvent donc pas apparaître. Choisissez la présentation du menu dans Options des dossiers › Affichage : un menu complet avec les services regroupés (par défaut), un menu complet avec les services listés un par un, ou le menu court de Windows 11 avec **Afficher plus d’options**. Un clic droit avec `⌥` ou `⇧F10` ouvre toujours le menu complet.
- **Renommage direct et par lots** — `F2` ou un second clic lent ne sélectionne que le nom sans l’extension. Sélectionnez plusieurs éléments et renommez-en un pour obtenir `Holiday (1).jpg`, `Holiday (2).jpg`… Un avertissement s’affiche avant de modifier une extension visible.
- **Menu `Nouveau ▸` intelligent** — Modèles Texte, Markdown, Texte enrichi, Script shell et Archive ZIP toujours disponibles, plus les modèles Word, Excel, PowerPoint, LibreOffice et WPS détectés automatiquement et affichés uniquement s’ils sont installés, ainsi que vos propres modèles dans `~/Library/Application Support/Arbor/Templates/`.
- **Gestionnaire d’archives 7z, ZIP et TAR intégré** — Double-cliquez sur une archive `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz` ou `.tar` pour la parcourir comme un dossier, avec Coup d’œil via la barre d’espace et extraction d’un seul élément. Compressez avec des formats rapides ou une boîte de dialogue **Ajouter à l’archive…** façon 7-Zip (niveau de compression, LZMA2/PPMd, archives solides, découpage en volumes, exclusion des métadonnées et protection par mot de passe — AES-256 lorsque 7-Zip est installé).
- **Ouvrir avec pour les fichiers et les dossiers** — Faites un clic droit sur un fichier, un dossier, un mélange des deux ou la zone vide d’un dossier pour accéder à **Ouvrir avec ▸**. Le menu liste les apps qui déclarent à macOS pouvoir ouvrir chacun des éléments sélectionnés, l’app par défaut de macOS en premier pour les fichiers. **Choisir une autre application…** ouvre un sélecteur listant toutes les apps installées sous Épinglées, Suggérées et Autres apps, avec une recherche. L’app que vous y choisissez est épinglée en haut de Ouvrir avec pour ce type de fichier (les dossiers ont leur propre liste) jusqu’à ce que vous la désépingliez, et n’importe quelle app peut être masquée de la liste. Pour des fichiers d’un même type, le sélecteur peut aussi faire d’une app l’app par défaut de macOS (**Toujours utiliser cette app pour ouvrir les fichiers .ext**) puis revenir en arrière avec **Supprimer l’app par défaut**, qui rétablit l’app qu’utilisait macOS avant qu’Arbor ne la change. Propriétés affiche **S’ouvre avec … Modifier…**, qui ouvre le même sélecteur. Arbor n’a aucune connaissance intégrée d’une app particulière : un éditeur ou un IDE fraîchement installé apparaît dès que macOS en a connaissance.
- **Tags du Finder et Propriétés à plusieurs onglets** — Attribuez des tags de couleur macOS (`Red`…`Gray` ou tags personnalisés) depuis le menu contextuel **Tags ▸**, voyez les pastilles de couleur dans toutes les dispositions et filtrez avec `tag:` dans la recherche. **Propriétés** (`⌥Return` / `⌘I`) propose un champ de nom de fichier modifiable sur toute la largeur, les onglets **Général**, **Détails** (EXIF et sommes de contrôle SHA-256/MD5 à la demande) et **Permissions** POSIX en direct.
- **Suppression sûre, Corbeille et Annuler/Rétablir complets** — `Delete` / `⌘⌫` place dans la Corbeille ; `⇧Delete` / `⌥⌘⌫` supprime définitivement après confirmation ; `⇧⌘⌫` vide la Corbeille. `⌘Z` / `⇧⌘Z`, valables dans toute l’app, annulent et rétablissent les copies, déplacements, renommages, suppressions, créations de dossiers ou de fichiers et compressions.

### Réseau, raccourci global et Options des dossiers
- **Partages réseau** — Se connecter au serveur (`⌘K`) et Connecter un lecteur réseau pour SMB, NFS, WebDAV et FTP (`\\server\share` ou `smb://server/share`), avec reconnexion facultative au démarrage.
- **Ouvrez-le de n’importe où** — Raccourci clavier global facultatif (par ex. `⌥⌘E`, comme `Win+E`) et *Ouvrir Arbor à la connexion*.
- **Options des dossiers (`⌘,`)** — La boîte de dialogue à 3 onglets de l’Explorateur (*Général*, *Affichage*, *Rechercher*) avec OK / Annuler / Appliquer et Paramètres par défaut : emplacement d’ouverture, ouverture en un seul clic (avec soulignement au survol), cases à cocher des éléments, affichage compact, masquage des extensions des fichiers dont le type est connu, fichiers cachés et fichiers protégés du système, réouverture des fenêtres précédentes au démarrage, comportement de la touche Retour arrière, saisie directe dans la recherche, et plus encore.
- **Boutons de fenêtre façon Windows (facultatif)** — Options des dossiers › Affichage permet de remplacer les feux tricolores par les boutons Réduire, Agrandir / Niveau inférieur et Fermer de Windows 11, à droite de la barre de titre, avec le bouton Fermer rouge au survol. Désactivé par défaut.
- **Écran de bienvenue au premier lancement** — Une seule page pour choisir les boutons de fenêtre façon Mac ou Windows, le menu contextuel complet ou court et l’affichage des extensions de fichiers, avec en plus **Utiliser Arbor à la place de Finder** et **Ouvrir Arbor à la connexion**. Pour la revoir : Aide › **Afficher à nouveau l'écran de bienvenue**.
- **Utilisez Arbor à la place du Finder** — Options des dossiers › Général › **Faire d’Arbor l’app par défaut** envoie vers Arbor les commandes **Afficher dans le Finder** et équivalentes des autres apps (éditeurs, téléchargements des navigateurs, etc.), et demande à macOS d’ouvrir aussi les dossiers avec Arbor. Les versions récentes de macOS conservent le Finder pour les dossiers ouverts depuis le Bureau, le Dock et certaines apps ; la boîte de dialogue indique ce qui a été pris en compte. **Restaurer le Finder** annule l’opération. (Non disponible dans l’édition App Store.)

---

## Raccourcis clavier

Les raccourcis de l’Explorateur fonctionnent en parallèle des raccourcis Mac habituels (sur un clavier Mac, Alt correspond à `⌥`) :

| Action | Explorateur | Mac |
| --- | --- | --- |
| Ouvrir l’élément sélectionné | `Enter` | `⌘↓` |
| Ouvrir un dossier dans un nouvel onglet | Clic du milieu | |
| Ouvrir un dossier dans sa première app épinglée (Ouvrir avec) | | Double-clic avec `⌥` |
| Précédent / Suivant | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Remonter d’un niveau | `⌥↑` | `⌘↑` |
| Renommer | `F2` | |
| Couper / Copier / Coller | | `⌘X` / `⌘C` / `⌘V` |
| Annuler un Couper en attente | `Esc` | `Esc` |
| Copier en tant que chemin d’accès | | `⌥⌘C` |
| Annuler / Rétablir | | `⌘Z` / `⇧⌘Z` |
| Placer dans la Corbeille | `Delete (⌦)` | `⌘⌫` |
| Supprimer définitivement | `⇧Delete` | `⌥⌘⌫` |
| Vider la Corbeille | | `⇧⌘⌫` |
| Nouveau dossier / Nouveau fichier texte | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Modifier la barre d’adresse | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Rechercher | `F3` | `⌘F` |
| Actualiser | `F5` | `⌘R` |
| Propriétés | `⌥Enter` | `⌘I` |
| Menu contextuel complet | `⇧F10` | Clic droit avec `⌥` |
| Volet de visualisation | `⌥P` | `⌥⌘P` |
| Volet des détails | `⌥⇧P` | `⇧⌥⌘P` |
| Double volet / changer de volet actif | `F6` | `⌥⌘2` |
| Coup d’œil | | `Space`, `⌘Y` |
| Changer de disposition (1…8) / zoom | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Se connecter au serveur | | `⌘K` |
| Premier / dernier élément | `Home` / `End` | |
| Nouvel onglet / rouvrir / dupliquer / fermer l’onglet | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Ce Mac / Accueil / Éléments masqués | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Éditions

Arbor produit deux éditions à partir du même code source :

| | Téléchargement direct (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distribution** | GitHub Releases (notarisée), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (gratuit) · [Bêta publique TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | Non (utilise les autorisations de dossiers standard de macOS / l’Accès complet au disque) | Oui (demande l’autorisation à la première ouverture d’un dossier et la conserve via un signet à portée de sécurité) |
| **Mises à jour** | Mises à jour automatiques via Sparkle | App Store |
| **Gestionnaire de dossiers par défaut** | Oui | Non (restriction de la sandbox) |

---

## Compiler à partir des sources

**Prérequis :** macOS 14+, Xcode 16+ et [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Lancer dans un dossier ou une langue précis :

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Architecture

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

## Licence

Arbor est un logiciel open source publié sous [licence MIT](../../LICENSE).
