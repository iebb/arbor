<div align="center">

# Arbor

**La experiencia del Explorador de archivos de Windows, creada de forma nativa para macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Español** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Cortar y pegar de verdad (`⌘X` / `⌘V`) · `Enter` para abrir · `F2` para cambiar nombre · Barra de direcciones con entrada directa · Gestor de archivos 7z/ZIP/TAR integrado · Modo de panel doble · Papelera y etiquetas de Finder · 20 idiomas · Velocidad nativa de AppKit

<br/>

**[Descargar la última versión](https://github.com/iebb/arbor/releases/latest)** · **[Sitio web](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Beta pública de TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Vista Detalles de Arbor con el panel de detalles](../screenshots/details-en.png)

</div>

---

## ¿Por qué Arbor?

Pasar de Windows a macOS suele implicar volver a aprender décadas de memoria muscular en la gestión de archivos. **Arbor** lleva al Mac todo el flujo de trabajo del Explorador de archivos de Windows 11, escrito desde cero en **Swift y AppKit** (sin Electron ni vistas web), para que siga siendo rápido, ligero y nativo, con pestañas de macOS, Vista rápida, arrastrar y soltar con Finder y modo oscuro.

- **La memoria muscular de siempre:** `⌘X` / `⌘V` corta y mueve archivos de verdad (los elementos cortados se atenúan y `Esc` cancela), `Enter` abre, `F2` cambia el nombre (seleccionando solo el nombre base) y `Backspace` vuelve atrás.
- **El diseño completo del Explorador:** árbol de carpetas a la izquierda, barra de ruta con migas de pan clicables y entrada directa de rutas y de `cmd`/`zsh`, barra de menús opcional dentro de la ventana, modo de panel doble (`⌥⌘2`), 8 diseños de iconos, lista, detalles y contenido, grupos contraíbles, paneles de vista previa y de detalles, y barra de estado.
- **Archivos comprimidos y herramientas avanzadas integradas:** comprime y extrae `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` y `.tar` con un cuadro de diálogo **Añadir al archivo** al estilo de 7-Zip; haz doble clic en un archivo comprimido para explorarlo como una carpeta; menú **Nuevo ▸** dinámico y **Propiedades** con varias pestañas (nombre de archivo editable, EXIF, sumas de comprobación SHA-256/MD5 y permisos POSIX).
- **20 idiomas:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska y العربية, seleccionables en los ajustes y con la terminología auténtica del Explorador de archivos de Windows 11.

---

## Capturas de pantalla

| Iconos grandes y panel de detalles (modo oscuro) | Opciones de carpeta (ajustes) |
| :---: | :---: |
| ![Arbor en modo oscuro con fotos](../screenshots/photos-dark-en.png) | ![Opciones de carpeta de Arbor](../screenshots/settings-en.png) |

| Grupos contraíbles | Cuadro de diálogo Propiedades |
| :---: | :---: |
| ![Grupos contraíbles de Arbor](../screenshots/grouped-en.png) | ![Propiedades de Arbor](../screenshots/properties-en.png) |

<div align="center">

![Vista Este Mac de Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Capturas de pantalla en chino simplificado</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Funciones

### Ventana y navegación
- **Pestañas nativas de macOS y modo de panel doble** — `⌘T`, el botón `+` de la barra de pestañas, `⇧⌘T` Volver a abrir pestaña cerrada, Duplicar pestaña, Cerrar otras pestañas, o **clic central** en cualquier carpeta; desactiva las pestañas en los ajustes si prefieres ventanas de una sola carpeta. Divide cualquier ventana en dos paneles con `⌥⌘2` (`F6` cambia el foco) o activa la clásica **barra de menús dentro de la ventana**, debajo de la barra de título.
- **Barra de direcciones con migas de pan y entrada directa** — Botones Atrás, Adelante, Subir y Actualizar; segmentos de ruta clicables con desplegables de subcarpetas; menú de desbordamiento `«` automático; clic derecho en Atrás/Adelante para ver el historial. Haz clic en un espacio vacío (o pulsa `⌘L` / `⌥D` / `F4`) para escribir rutas con autocompletado de carpetas (`~`, rutas relativas, rutas entre comillas, `This Mac`, `Trash`, `\\server\share`, `smb://…`) o ejecuta `cmd` / `zsh` para abrir Terminal en la carpeta actual.
- **Búsqueda y filtros con Spotlight** — Busca en la carpeta actual y sus subcarpetas mientras escribes mediante Spotlight (`MDQuery`), con recurso automático al sistema de archivos para volúmenes sin indexar, elementos ocultos y archivos ZIP. Admite comodines (`*.pdf`, `IMG_????.jpg`) y sintaxis de filtros (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Panel de navegación y Papelera** — Inicio, iCloud Drive, carpetas ancladas en Acceso rápido, carpetas frecuentes, Este Mac › unidades › carpetas, y **Papelera** (explora los elementos eliminados, **Restaurar** a su carpeta original, arrastrar y soltar a la Papelera y **Vaciar Papelera…**).
- **Barra de comandos y barra de estado** — `Nuevo ▾` · Cortar · Copiar · Pegar · Cambiar nombre · Compartir · Eliminar · `Ordenar ▾` · `Ver ▾` · `⋯` · Vista previa · Detalles, además del recuento de elementos en tiempo real, el número y tamaño de la selección, y botones rápidos para Detalles / Iconos grandes.

### Vistas y paneles
- **Los 8 diseños del Explorador** (`⌃⇧1`…`8`, zoom suave con `⌘+` / `⌘−`) — Iconos muy grandes, grandes, medianos y pequeños, Lista, **Detalles**, Mosaicos y **Contenido**. Cada carpeta recuerda su propio diseño, orden y agrupación.
- **Vista Detalles y espacio vacío como en Windows** — Nombre (con **puntos de color de las etiquetas de Finder** nativos), Fecha de modificación, Tipo, Tamaño (en KB, como en el Explorador), Etiquetas, Fecha de creación y Carpeta (en los resultados de búsqueda). Orden natural (`file2` antes que `file10`), carpetas primero, mostrar u ocultar columnas, reordenarlas arrastrando y *Ajustar todas las columnas*. Hacer clic, clic derecho o una selección por arrastre más allá de la última columna actúa sobre el espacio vacío de la carpeta, igual que en el Explorador de Windows.
- **Grupos contraíbles** — Agrupa por Nombre, Fecha de modificación (*Hoy*, *Ayer*, *La semana pasada*…), Tipo o Tamaño (*Diminuto*, *Pequeño*, *Mediano*…). Haz clic en el encabezado de un grupo para contraerlo o expandirlo, o haz clic derecho para contraer o expandir todos.
- **Panel de vista previa (`⌥P`) y panel de detalles (`⌥⇧P`)** — Panel de vista previa con Vista rápida, o panel de detalles al estilo de Windows 11 con miniaturas grandes, tipo de archivo, tamaño exacto en bytes, tamaño de carpeta y número de elementos en tiempo real, etiquetas de Finder, dimensiones de imagen y vídeo, duración de audio y vídeo, número de páginas de PDF, fechas y ubicación.
- **Este Mac** — Resumen rápido de las carpetas de usuario, las unidades montadas con barras de capacidad redondeadas, las ubicaciones de red asignadas y los favoritos.

### Operaciones con archivos y archivos comprimidos
- **Cortar, copiar y pegar de verdad** — Funciona con Finder a través del portapapeles del sistema; los elementos cortados aparecen atenuados hasta que se pegan (pulsa `Esc` para cancelar). Admite **Pegar alias** y la nomenclatura `name - Copy.ext` al pegar en la misma carpeta.
- **Gestión inteligente de conflictos y fusión de carpetas** — Reemplazar, Omitir o Conservar ambos, con *Hacer esto para todos los elementos actuales*. Las carpetas existentes se pueden fusionar (se pregunta una sola vez en el nivel superior; las carpetas anidadas se fusionan sin preguntar y solo se consulta cuando hay archivos en conflicto).
- **Arrastrar y soltar** — En el mismo volumen mueve y entre volúmenes distintos copia; mantén `⌥` para copiar o `⌘` para mover. Funciona dentro de Arbor, entre pestañas y paneles, sobre la Papelera de la barra lateral y con Finder.
- **Servicios de las aplicaciones instaladas** — El menú contextual incluye un submenú **Servicios ▸** con los servicios de archivo y las acciones rápidas de Automator que las aplicaciones instaladas y tus propios flujos de trabajo ofrecen para la selección (herramientas de comparación, terminales, compresores…), incluidos los que Apple limita a Finder, ya que Arbor ocupa el lugar de Finder. Los servicios desactivados en Ajustes del Sistema › Teclado › Funciones rápidas de teclado › Servicios se ocultan, y los recién instalados aparecen en menos de 30 segundos. Las extensiones de Finder (como los menús de Dropbox u OneDrive) solo se ejecutan dentro de Finder, por lo que no pueden aparecer. Elige el diseño del menú en Opciones de carpeta › Ver: un menú completo con los servicios agrupados (predeterminado), un menú completo con los servicios uno a uno, o el menú corto de Windows 11 con **Mostrar más opciones**. `⌥`-clic derecho o `⇧F10` siempre abren el menú completo.
- **Cambio de nombre en línea y por lotes** — `F2` o un segundo clic lento selecciona solo el nombre base. Selecciona varios elementos y cambia el nombre de uno para generar `Holiday (1).jpg`, `Holiday (2).jpg`… Avisa antes de cambiar una extensión visible.
- **Menú `Nuevo ▸` inteligente** — Plantillas de texto, Markdown, texto enriquecido, script de shell y archivo ZIP siempre disponibles, además de plantillas de Word, Excel, PowerPoint, LibreOffice y WPS detectadas automáticamente que solo se muestran si están instalados, y plantillas propias en `~/Library/Application Support/Arbor/Templates/`.
- **Gestor de archivos 7z, ZIP y TAR integrado** — Haz doble clic en archivos `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz` o `.tar` para explorarlos como carpetas, con Vista rápida mediante la barra espaciadora y extracción de entradas individuales. Comprime con formatos rápidos o con un cuadro de diálogo **Añadir al archivo…** al estilo de 7-Zip (nivel de compresión, LZMA2/PPMd, archivos sólidos, división en volúmenes, exclusión de metadatos y protección con contraseña: AES-256 cuando 7-Zip está instalado).
- **Abrir con para archivos y carpetas** — Haz clic derecho en cualquier archivo, carpeta, combinación de ambos o en el espacio vacío de una carpeta para ver **Abrir con ▸**. Muestra las aplicaciones que declaran a macOS que pueden abrir todos los elementos seleccionados, con la predeterminada de macOS primero en el caso de los archivos. **Elegir otra aplicación…** abre un selector con todas las aplicaciones instaladas en Fijadas, Sugeridas y Otras aplicaciones, con búsqueda. La aplicación que abras desde él se fija en la parte superior de Abrir con para ese tipo de archivo (las carpetas tienen su propia lista) hasta que la desfijes, y cualquier aplicación se puede ocultar de la lista. Para archivos de un mismo tipo, el selector también puede convertir una aplicación en la predeterminada de macOS (**Usar siempre esta aplicación para abrir archivos .ext**) y deshacerlo con **Quitar predeterminada**, que vuelve a la aplicación que macOS usaba antes de que Arbor la cambiara. Propiedades muestra **Se abre con … Cambiar…**, que abre el mismo selector. Arbor no tiene conocimiento integrado de ninguna aplicación, así que un editor o IDE recién instalado aparece en cuanto macOS lo conoce.
- **Etiquetas de Finder y Propiedades con varias pestañas** — Asigna etiquetas de color de macOS (`Red`…`Gray` o etiquetas personalizadas) desde el menú contextual **Etiquetas ▸**, ve los puntos de color en todos los diseños y filtra con `tag:` en la búsqueda. **Propiedades** (`⌥Return` / `⌘I`) ofrece un campo de nombre de archivo editable a todo lo ancho, **General**, **Detalles** (EXIF y sumas de comprobación SHA-256/MD5 bajo demanda) y **Permisos** POSIX en tiempo real.
- **Eliminación segura, Papelera y Deshacer/Rehacer completos** — `Delete` / `⌘⌫` mueve a la Papelera; `⇧Delete` / `⌥⌘⌫` elimina permanentemente tras confirmar; `⇧⌘⌫` vacía la Papelera. `⌘Z` / `⇧⌘Z` en toda la aplicación deshace y rehace copias, movimientos, cambios de nombre, eliminaciones, nuevas carpetas o archivos y compresiones.

### Red, tecla de acceso rápido y Opciones de carpeta
- **Recursos compartidos de red** — Conectarse al servidor (`⌘K`) y Conectar a unidad de red para SMB, NFS, WebDAV y FTP (`\\server\share` o `smb://server/share`), con reconexión opcional al iniciar.
- **Ábrelo desde cualquier lugar** — Tecla de acceso rápido global opcional (p. ej., `⌥⌘E`, como `Win+E`) y *Abrir Arbor al iniciar sesión*.
- **Opciones de carpeta (`⌘,`)** — El cuadro de diálogo de 3 pestañas del Explorador (*General*, *Ver*, *Buscar*) con Aceptar / Cancelar / Aplicar y Restaurar valores predeterminados: ubicación de inicio, abrir con un solo clic (con subrayado al pasar el puntero), casillas de elementos, vista compacta, ocultar las extensiones de los tipos de archivo conocidos, archivos ocultos y protegidos del sistema operativo, restaurar las ventanas anteriores al iniciar, comportamiento de la tecla Retroceso, escribir para buscar, y mucho más.
- **Botones de ventana estilo Windows (opcional)** — En Opciones de carpeta › Ver puedes sustituir los semáforos por los botones Minimizar, Maximizar / Restaurar y Cerrar de Windows 11 a la derecha de la barra de título, con el Cerrar rojo al pasar el puntero. Desactivado de forma predeterminada.
- **Bienvenida en el primer inicio** — Una sola página para elegir botones de ventana estilo Mac o Windows, el menú contextual completo o corto y si se muestran las extensiones de archivo, además de **Usar Arbor en lugar de Finder** y **Abrir Arbor al iniciar sesión**. Vuelve a verla en Ayuda › **Mostrar la bienvenida de nuevo**.
- **Usa Arbor en lugar de Finder** — Opciones de carpeta › General › **Hacer de Arbor la opción predeterminada** envía a Arbor los comandos **Mostrar en el Finder** y similares de otras aplicaciones (editores, descargas de los navegadores, etc.) y pide a macOS que también abra las carpetas con Arbor. Las versiones recientes de macOS mantienen Finder para las carpetas abiertas desde el Escritorio, el Dock y algunas aplicaciones, y el cuadro de diálogo muestra qué cambios se aplicaron. **Restaurar Finder** lo deshace. (No disponible en la edición de la App Store).

---

## Atajos de teclado

Los atajos del Explorador funcionan junto con los atajos habituales de Mac (en un teclado de Mac, Alt es `⌥`):

| Acción | Explorador | Mac |
| --- | --- | --- |
| Abrir el elemento seleccionado | `Enter` | `⌘↓` |
| Abrir carpeta en una pestaña nueva | Clic central | |
| Abrir carpeta con su primera aplicación fijada (Abrir con) | | `⌥`-doble clic |
| Atrás / Adelante | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Subir un nivel | `⌥↑` | `⌘↑` |
| Cambiar nombre | `F2` | |
| Cortar / Copiar / Pegar | | `⌘X` / `⌘C` / `⌘V` |
| Cancelar un Cortar pendiente | `Esc` | `Esc` |
| Copiar como ruta de acceso | | `⌥⌘C` |
| Deshacer / Rehacer | | `⌘Z` / `⇧⌘Z` |
| Eliminar a la Papelera | `Delete (⌦)` | `⌘⌫` |
| Eliminar permanentemente | `⇧Delete` | `⌥⌘⌫` |
| Vaciar Papelera | | `⇧⌘⌫` |
| Nueva carpeta / Nuevo archivo de texto | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Editar la barra de direcciones | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Buscar | `F3` | `⌘F` |
| Actualizar | `F5` | `⌘R` |
| Propiedades | `⌥Enter` | `⌘I` |
| Menú contextual completo | `⇧F10` | `⌥`-clic derecho |
| Panel de vista previa | `⌥P` | `⌥⌘P` |
| Panel de detalles | `⌥⇧P` | `⇧⌥⌘P` |
| Panel doble / cambiar el foco de panel | `F6` | `⌥⌘2` |
| Vista rápida | | `Space`, `⌘Y` |
| Cambiar de diseño (1…8) / zoom | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Conectarse al servidor | | `⌘K` |
| Primer / último elemento | `Home` / `End` | |
| Nueva pestaña / volver a abrir / duplicar / cerrar pestaña | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Este Mac / Inicio / Elementos ocultos | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Ediciones

Arbor genera dos ediciones a partir del mismo código fuente:

| | Descarga directa (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distribución** | GitHub Releases (notarizada), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (gratis) · [Beta pública de TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | No (usa los permisos de carpeta estándar de macOS / Acceso total al disco) | Sí (pide permiso la primera vez que abres una carpeta y lo guarda en un marcador con ámbito de seguridad) |
| **Actualizaciones** | Actualizaciones automáticas con Sparkle | App Store |
| **Visor de carpetas predeterminado** | Sí | No (restricción del sandbox) |

---

## Compilar desde el código fuente

**Requisitos:** macOS 14+, Xcode 16+ y [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Abrir en una carpeta o idioma concretos:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Arquitectura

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

## Licencia

Arbor es software de código abierto publicado bajo la [licencia MIT](../../LICENSE).
