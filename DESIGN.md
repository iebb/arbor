# Arbor Design System

Arbor is a native macOS (Swift + AppKit, no SwiftUI) file manager that brings Windows 11 File
Explorer's ergonomics and keyboard workflow to macOS. This document defines the visual language,
geometry tokens, color rules, AppKit layout standards, and website design system so every window,
dialog, and marketing surface stays sharp, aligned, and cohesive.

---

## 1. Design Philosophy

1. **Crisp, structured geometry — not puffy pills.**
   Windows File Explorer feels fast and legible because edges are disciplined and tight. Controls,
   cards, address bars, and search fields use minimal continuous rounding (`3–5pt` in the app,
   `4–6px` on the website), and drive capacity bars use straight vertical fill cuts with a minimal
   `1.5pt` outer corner radius. Never use full-capsule (`height / 2`) pill radii on inputs, search
   bars, or capacity tracks.
2. **Native AppKit craft.**
   Use real AppKit controls (`NSTableView`, `NSOutlineView`, `NSCollectionView`, `NSGridView`,
   `NSSplitViewController`, `QLPreviewView`) with custom lightweight layer-backed chrome where
   system controls introduce unwanted artifacts (such as macOS 26 capsule `NSSearchField` bezels
   or dark glass `NSTabView` strips).
3. **Mathematical alignment over visual approximation.**
   Margins, label colon axes, control widths, card edges, and vertical icon rails must align
   deterministically via Auto Layout — never by eyeballing frames or letting `NSStackView`
   silently compress or center overflowing controls.
4. **High information density with calm contrast.**
   Files, dates, sizes, tags, and paths are the focus. Chrome recedes behind quiet `1pt` adaptive
   borders and subtle tinted surfaces that respond dynamically to Light and Dark Mode.
5. **One command path, keyboard first.**
   Every toolbar button, context menu item, in-window menu entry, and Explorer shortcut invokes
   the same `BrowserViewController` action and enablement rule (`canPerform`).

---

## 2. Geometry & Spacing Tokens (`ArborMetrics`)

Defined in `Arbor/UI/Common/UIKitExtras.swift`:

| Token | Value | Usage |
| --- | --- | --- |
| `ArborMetrics.controlCornerRadius` | `5 pt` | Address bar (`AddressBoxView`), search box (`SearchBoxView`), `ArborTabControl` outer track, `AdvancedSettingsList` |
| `ArborMetrics.cardCornerRadius` | `5 pt` | `BorderedCardView` containers in Folder Options, Properties, and Add to Archive |
| `ArborMetrics.selectionCornerRadius` | `4 pt` | Selection highlights in Details rows, Icon Grid tiles, Navigation Pane rows, and This Mac tiles |
| `ArborMetrics.thumbnailCornerRadius` | `3 pt` | Photo/media thumbnails in Icon Grid and Details Pane |
| Active tab segment radius | `3.5 pt` | Selected tab inside `ArborTabControl` |
| `CapacityBar` radius | `1.5 pt` | Used-space drive bars (`12 pt` tall) on This Mac, with straight vertical fill edges clipped to the track |
| `ArborMetrics.barHeight` | `28 pt` | Height of `AddressBoxView`, `SearchBoxView`, and standard toolbar `HoverButton`s |

### Chrome Bar Heights & Margins

All main-window horizontal chrome shares symmetric **`10 pt`** leading/trailing outer margins
(Status Bar text inset `12 pt` to align cleanly with the sidebar content).

| Surface | Container Height | Control Height | Notes |
| --- | --- | --- | --- |
| In-Window Menu Bar (`InWindowMenuBarView`) | `28 pt` | `22 pt` | Optional (`Always show menus`), `3 pt` vertical breathing room |
| Address Bar (`AddressBarView`) | `42 pt` | `28 pt` | Navigation buttons + `AddressBoxView` + `SearchBoxView` (`22%` width, `168 pt` or more while there's room, never below `76 pt`) |
| Command Bar (`CommandBarView`) | `38 pt` | `28 pt` | Left actions, right `Preview` / `Details` toggles, `1 × 20 pt` centered separators |
| Status Bar (`StatusBarView`) | `26 pt` | `20 pt` | Item/selection summary + spinner on left; compact view toggles on right (never `28 pt`, which clips) |

### Dialog & Panel Spacing

| Parameter | Standard |
| --- | --- |
| Outer dialog padding | `16–20 pt` (`16 pt` for tabbed dialogs, `20 pt` for wide action dialogs like Add to Archive) |
| Tab strip to main card gap | `10 pt` |
| Card inner padding | `9–14 pt` horizontal (`12 pt` default), `9–12 pt` vertical |
| Section heading to card gap | `4–6 pt` (heading inset `2 pt` leading) |
| Form grid column spacing | `10 pt` between right-aligned colon labels and controls |
| Form grid row spacing | `6–9 pt` with explicit uniform row heights (`24 pt` for popups/combos) |
| Footer button spacing | `8 pt` between `Cancel` / `OK` / `Apply`; minimum button width `78–82 pt` |
| Right-edge alignment | Footer primary button trailing edge aligns with the card's trailing edge (`-16 pt` or `-20 pt`) |

---

## 3. Color System & Appearance

Arbor adapts live to macOS Light Mode (`.aqua`) and Dark Mode (`.darkAqua`).

### Dynamic Layer Rule

Never bake `NSColor.separatorColor.cgColor` once in `init`. Custom layer-backed views
(`WindowBackgroundView`, `BorderedCardView`, `AddressBoxView`, `SearchBoxView`, `ArborTabControl`,
`AdvancedSettingsList`) MUST override `wantsUpdateLayer = true` and assign CGColors inside
`updateLayer()` wrapped in:

```swift
effectiveAppearance.performAsCurrentDrawingAppearance {
    let isDark = effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
    ...
}
```

### Surface & Border Palette

| Role | Light Mode | Dark Mode |
| --- | --- | --- |
| Window chrome & dialog background | `NSColor.windowBackgroundColor` | `NSColor.windowBackgroundColor` |
| Input / list / address / search fill | `NSColor.textBackgroundColor` | `NSColor.textBackgroundColor` |
| This Mac / content canvas | `NSColor.controlBackgroundColor` | `NSColor.controlBackgroundColor` |
| Card surface tint (`BorderedCardView`) | `black @ 2%` | `white @ 3.5%` |
| Card & input idle border (`1 pt`) | `black @ 13–16%` | `white @ 13–14%` |
| Focused input border (`1.5 pt`) | `NSColor.controlAccentColor` | `NSColor.controlAccentColor` |
| Selection fill | `controlAccentColor @ 18–22%` | `controlAccentColor @ 18–22%` |
| Selection border (`1 pt`) | `controlAccentColor @ 50–55%` | `controlAccentColor @ 50–55%` |
| Hover fill | `labelColor @ 5%` | `labelColor @ 5%` |
| Tab control track fill | `black @ 6%` | `white @ 8%` |
| Tab control selected segment | `#FFFFFF` | `white 28%` opaque |
| Drive capacity fill (normal / >90%) | `controlAccentColor` / `systemRed` | `controlAccentColor` / `systemRed` |

### Finder Tags Palette (`Arbor/Core/FinderTags.swift`)

Native macOS Finder tag colors render as crisp overlapping circular dots (`7.5–8 pt` diameter)
using Apple's standard 7-color tag palette (`Red`, `Orange`, `Yellow`, `Green`, `Blue`, `Purple`,
`Gray`). In non-grid layouts (Details, List, Tiles, Content), horizontal space is explicitly
reserved for the dots so filenames truncate cleanly before reaching them.

---

## 4. Typography

System SF Pro (`NSFont.systemFont`) with tabular/monospaced faces where alignment matters:

| Role | Font | Color |
| --- | --- | --- |
| File names (Details / Navigation / Address edit) | `13 pt Regular` | `.labelColor` |
| Toolbar / Command Bar / Breadcrumbs / Search | `12.5 pt Regular` (active breadcrumb `.medium`) | `.labelColor` |
| Dialog section headings (`Compress`, `Options`, `Browse folders`) | `12 pt Semibold` | `.labelColor` |
| Details Pane primary title | `14 pt Semibold` | `.labelColor` |
| Group headers (`Today (3)`) & This Mac section headings | `12.5–13 pt Semibold` | `.controlAccentColor` / `.secondaryLabelColor` |
| Secondary columns (Date, Type, Size) & form labels | `12–12.5 pt Regular` | `.secondaryLabelColor` |
| Dialog checkboxes & radios | `12–12.5 pt Regular` | `.labelColor` |
| Status bar, helper notes, Details Pane field captions | `11–11.5 pt Regular/Medium` | `.secondaryLabelColor` |
| Checksums (`SHA-256`, `MD5`) & POSIX octal mode | `10.5–12 pt Monospaced` | `.secondaryLabelColor` |

### Truncation & Wrapping
- Paths, locations, UTIs, and hashes use `.byTruncatingMiddle` with horizontal compression
  resistance `.defaultLow` so they shrink cleanly inside fixed-width dialogs.
- Filenames in tables and lists use `.byTruncatingTail`; grid icons allow up to 2 wrapped lines.
- Helper notes wrap naturally to their card's inner width (`maximumNumberOfLines = 0`, vertical
  compression resistance `.required`) to accommodate longer translations across all 20 languages.

---

## 5. AppKit Component Patterns & Guardrails

### Address Bar & Search Box (`Arbor/UI/AddressBar/AddressBarView.swift`)
- `AddressBoxView` and `SearchBoxView` MUST remain visual twins: identical `28 pt` height, `5 pt`
  continuous corners, `1 pt` idle border, `1.5 pt` accent focus border, and `textBackgroundColor`.
- Do NOT revert `SearchBoxView` to `NSSearchField`; macOS 26 Tahoe forces a full-capsule bezel on
  `NSSearchField` regardless of layer corner radius.
- Clicking empty space in `AddressBoxView` enters direct path editing (`F4` / `⌘L`) with inline
  folder autocomplete; `Escape` cancels cleanly back to breadcrumbs.
- `SearchBoxView` debounces live queries (`220 ms`), submits immediately on `Return`, clears on
  `Escape` or clear button click, and dims to `alphaValue = 0.55` when disabled (e.g. on This Mac).

### Tabbed Dialogs (`Folder Options`, `Properties`)
- Always pair `ArborTabControl` with `NSTabView(tabViewType: .noTabsNoBorder)` hosted inside a
  `BorderedCardView(showsSurfaceFill: false)`. Never use standard macOS `NSTabView` top tabs,
  which draw opaque dark-glass strips on macOS 26.
- Every section card inside `General` / `View` / `Search` uses `BorderedCardView` with an aligned
  `28 × 28 pt` accent SF Symbol rail (`12 pt` leading, `10 pt` gap to content) so icons form one
  unbroken vertical line down the dialog.

### Form Grids (`NSGridView`)
- Always set:
  - `column(at: 0).xPlacement = .trailing` with an explicit column width for right-aligned colon labels.
  - `column(at: 1).xPlacement = .fill` and uniform explicit control widths so popups, combo boxes,
    and text fields align on both leading and trailing edges.
  - Explicit uniform row heights (`row(at: i).height = 24`) when mixing `NSPopUpButton` and
    `NSComboBox` (their intrinsic alignment insets differ on macOS).
  - `setContentHuggingPriority(.required, for: .vertical)` so a grid beside a taller column never
    inserts giant vertical whitespace between rows.

### Checkboxes, Cards & Alert Accessory Views
- Inside card containers, prefer explicit leading/trailing Auto Layout constraints (`leading + 12`,
  `trailing <= -12`) or width-verified stacks so long checkbox labels never exceed card width and
  cause AppKit to shift or center sibling checkboxes.
- Empty-title matrix checkboxes (such as Properties → Permissions `Read / Write / Execute`) MUST
  set `imagePosition = .imageOnly` alongside centered column placement (`xPlacement = .center`)
  to eliminate AppKit's phantom trailing title inset.
- `NSAlert.accessoryView` controls wrapped in an `NSStackView` must carry explicit Auto Layout
  width constraints (`widthAnchor.constraint(equalToConstant: 320)`), because `NSStackView` turns
  off `translatesAutoresizingMaskIntoConstraints` and ignores initial frame widths.

### Side Panes & Content Views
- Both `PreviewPaneController` and `DetailsPaneController` use `WindowBackgroundView` as their
  root so pane transitions stay crisp in Light and Dark Mode.
- `DetailsPaneController` scales thumbnail dimensions proportionally inside a `176 × 124 pt` max
  box so `thumbnailCornerRadius` clips the actual image edges rather than a square letterbox.
- `NameCellView.setEditing(_:)` hides tag dots during inline rename and restores visibility when
  editing ends.

---

## 6. Localization & Ergonomics

- Every visible string is wrapped in `String(localized:)` and maintained across all 20 supported
  languages (`en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `es`, `fr`, `de`, `pt-BR`, `it`, `ru`, `nl`,
  `pl`, `tr`, `uk`, `vi`, `th`, `id`, `sv`, `ar`).
- Follow Windows 11 File Explorer wording in each target language.
- Never crowd multiple label+popup pairs onto one horizontal line (e.g. `Open Arbor to:` and
  `Language:` live in a dedicated 2-row grid so verbose translations never clip).

---

## 7. Website Design System (`website/`)

The marketing site at `https://arbor.ieb.app/` mirrors the app's sharp, no-nonsense aesthetic in
a light cobalt-blue and rose-pink palette (`website/styles.css`):

| Token | Value | Usage |
| --- | --- | --- |
| `--bg` | `#ffffff` | Page canvas |
| `--surface` | `#f5f8fd` | Subtle cool-blue cards and alternating sections |
| `--surface-pink` | `#fdf4f8` | Soft rose-pink accent surfaces (star count pill, highlights) |
| `--line` / `--line-pink` | `#d8e1ef` / `#f3cfe0` | Crisp `1px` borders |
| `--ink` / `--ink-2` / `--ink-3` | `#0f172a` / `#475569` / `#64748b` | Primary, secondary, and muted text |
| `--blue` / `--blue-hover` | `#2563eb` / `#1d4ed8` | Primary actions, links, active states |
| `--pink` / `--pink-soft` | `#db2777` / `#fce7f3` | Secondary gradient accents and highlights |
| `--r-sm` / `--r-md` | `4px` / `6px` | Sharp Windows Fluent corner radii across buttons, cards, and mockups |

### Website Rules
- Top bar (`54px`) features a `2px` cobalt-to-rose top hairline and crisp `4px` controls.
- Mobile layouts (`390px` viewport and above) must maintain `0px` horizontal overflow, full-width
  stacked CTAs, and clean single-column cards without hiding nested interactive elements.
- Showcase real 2x Retina Light & Dark screenshots of Arbor (`website/assets/screenshots/`) plus
  the interactive direct-input address bar demo.

---

## 8. Visual Audit Workflow

Before committing UI changes, build the Debug target and capture 2x Retina screenshots of every
window, dialog, and tab in both Light and Dark Mode:

```bash
xcodebuild -project Arbor.xcodeproj -scheme Arbor -configuration Debug -derivedDataPath build/DerivedData build
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor --audit-ui /tmp/arbor-ui-audit
```

Inspect every captured PNG (`main-light/dark`, `thismac-light`, `compress-light/dark`,
`settings-general/view/search`, `props-general/details/perms`) to confirm:
- Zero clipped text, overlapping rows, or misaligned controls.
- Identical `5pt` rounding and borders on Address Bar and Search Box, and straight-edged drive capacity bars (`1.5pt` outer corners).
- Crisp visible `1pt` card borders in both Light and Dark Mode.
- Clean zero-warning builds across `make test` and the `Arbor App Store` Release scheme.
