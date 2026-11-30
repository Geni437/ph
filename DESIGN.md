---
name: Awaken City Church Admin
description: The church's own operating desk for its people, giving, content and broadcasts. Windows desktop, light by default.
colors:
  olive: "#4D6119"
  olive-container: "#E2EACD"
  on-olive-container: "#212A09"
  teal: "#396575"
  teal-container: "#DCE8EA"
  ivory-ground: "#FAF7F2"
  parchment: "#F1ECE3"
  parchment-high: "#ECE7DC"
  parchment-highest: "#E0D9C8"
  ink: "#212A09"
  ink-muted: "#5A5568"
  border: "#B8AFA0"
  hairline: "#DCD4C4"
  error: "#B3403A"
  rail-olive: "#27310F"
  rail-ink: "#F1ECE3"
  rail-ink-muted: "#B9BBA6"
  lime: "#C2DD3B"
  status-up: "#2F7D4F"
  status-wait: "#9A6A12"
  on-air: "#B3261E"
  studio-ground: "#0F120E"
  studio-panel: "#171B15"
  studio-raised: "#20251C"
  studio-line: "#2E3529"
  studio-ink: "#E9EBE3"
  studio-muted: "#9AA190"
  tally-program: "#E5484D"
  tally-preview: "#3DB26B"
  studio-warn: "#E3B25C"
typography:
  page-title:
    fontFamily: "Manrope, Segoe UI, sans-serif"
    fontSize: "20px"
    fontWeight: 600
    lineHeight: 1.25
  section-title:
    fontFamily: "Manrope, Segoe UI, sans-serif"
    fontSize: "15px"
    fontWeight: 700
    lineHeight: 1.3
  body:
    fontFamily: "Manrope, Segoe UI, sans-serif"
    fontSize: "14px"
    fontWeight: 500
    lineHeight: 1.4
  meta:
    fontFamily: "Manrope, Segoe UI, sans-serif"
    fontSize: "13px"
    fontWeight: 500
    lineHeight: 1.35
  overline:
    fontFamily: "Manrope, Segoe UI, sans-serif"
    fontSize: "11px"
    fontWeight: 600
    letterSpacing: "0.08em"
  button:
    fontFamily: "Manrope, Segoe UI, sans-serif"
    fontSize: "16px"
    fontWeight: 800
rounded:
  hairline: "4px"
  control: "8px"
  logo-tile: "10px"
  table: "12px"
  outlined: "16px"
  pill: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
  xxl: "24px"
  xxxl: "32px"
components:
  button-primary:
    backgroundColor: "{colors.olive}"
    textColor: "{colors.ivory-ground}"
    rounded: "{rounded.pill}"
    height: "40px"
    padding: "0 20px"
  button-outlined:
    backgroundColor: "{colors.ivory-ground}"
    textColor: "{colors.olive}"
    rounded: "{rounded.outlined}"
    height: "36px"
    padding: "4px 12px"
  nav-item-active:
    backgroundColor: "{colors.rail-olive}"
    textColor: "{colors.rail-ink}"
    rounded: "{rounded.control}"
    height: "40px"
  search-field:
    backgroundColor: "{colors.ivory-ground}"
    textColor: "{colors.ink}"
    rounded: "{rounded.control}"
    height: "40px"
    width: "320px"
  status-chip:
    backgroundColor: "{colors.olive-container}"
    textColor: "{colors.on-olive-container}"
    rounded: "{rounded.pill}"
  data-table:
    backgroundColor: "{colors.ivory-ground}"
    textColor: "{colors.ink}"
    rounded: "{rounded.table}"
  data-table-header:
    backgroundColor: "{colors.parchment}"
    textColor: "{colors.ink}"
    typography: "{typography.section-title}"
  segmented-selected:
    backgroundColor: "{colors.olive-container}"
    textColor: "{colors.on-olive-container}"
---

# Design System: Awaken City Church Admin

Scope: the Windows desktop admin (`lib/desktop_admin/`). The members and camera apps share
the same tokens (`lib/core/theming/`) but have their own type and layout choices; this file
does not govern them.

## Overview

**Creative North Star: "The Parish Control Room"**

A working desk for church staff: the office team, leadership and the media team. It is used
for long sessions on a 1920×1080 Windows screen, often DPI-scaled. The room is ivory and
quiet. A deep olive rail on the left holds the logo and the way around. Content sits on
the ivory ground in hairline-bordered containers with no lift. The Studio is the one dark
room: during a service the producer works on a near-black console where colour means
tally (red is on air, green is next), the way a broadcast desk reads.

Density is set for mouse and keyboard, not touch: 40 px controls, 4-based spacing, tables
that fill the width. Brand shows in a few precise places: the olive rail, the lime marker
on the active page, the olive primary action. It does not show as decoration. Status is
only shown when a system has confirmed it. Empty states say what is missing and where
data comes from, and never stand in a fake number.

**Key Characteristics:**
- Ivory ground, olive rail, one olive primary action per view.
- Flat: hairline borders and tonal steps instead of shadows.
- One workhorse sans (Manrope) at every level; no display serif in the admin.
- Tables are the main content form; status lives in small pill chips.
- The Studio is a separate dark console with broadcast tally colours.

## Colors

An earthy olive-and-ivory palette taken from the Awaken logo (the cross's olive, the
dove's blue-grey teal), with lime kept as a signal and never used as a fill.

### Primary
- **Cross Olive** (`olive`): the one primary action per view (Add day, Save, Go live sits
  outside this rule), links in attention rows, focus and selection. 4.5:1 on white.
- **Olive Wash** (`olive-container`, text `on-olive-container`): the selected course row,
  the selected segment in segmented buttons, the "Published" chip.

### Secondary
- **Dove Teal** (`teal`, container `teal-container`): broadcast and system information,
  such as TV and server status, and the secondary chart series.

### Tertiary
- **Rail Lime** (`lime`): the active page's icon in the rail, the avatar disc, and "on" or
  live accents. Only ever on the olive rail or the dark Studio, never on ivory, where it
  fails contrast.

### Neutral
- **Ivory Ground** (`ivory-ground`): the page and table body.
- **Parchment** (`parchment`, `parchment-high`, `parchment-highest`): the table header
  band, hover rows, and tonal steps that stand in for elevation.
- **Ink** (`ink`) for text; **Muted Ink** (`ink-muted`) for meta, counts, dates and
  inactive tab labels.
- **Hairline** (`hairline`) for container borders and row dividers; **Border** (`border`)
  for field outlines.
- **Rail Olive** (`rail-olive`) with **Rail Ink** / **Rail Ink Muted**: the sidebar only.

### Status
- **Up** (`status-up`), **Waiting** (`status-wait`), **On air** (`on-air`), **Error**
  (`error`): status chips and the broadcast chain. Each is paired with a word or icon,
  never colour alone.

### Studio (dark console)
- `studio-ground` → `studio-panel` → `studio-raised` are the console's three depths;
  `studio-line` divides them; `studio-ink` / `studio-muted` are its text.
- **Tally Program** (`tally-program`) frames PGM; **Tally Preview** (`tally-preview`)
  frames PVW; **Studio Warn** (`studio-warn`) marks a disconnected camera.

### Named Rules
**The Theme-Only Rule.** No hex in a widget. Every colour comes from `AppColors` or the
theme's `ColorScheme`; a rebrand touches `app_colors.dart` and `app_color_scheme.dart` and
nothing else.

**The Lime-Is-A-Signal Rule.** Lime appears only on the olive rail or the Studio, and only
to mean "this one" or "on". It is never a background for text on ivory.

**The Destructive-Is-Quiet Rule.** Row delete buttons are muted grey bins that turn
`error` only on hover or focus (`RowDeleteButton`). A column of red icons reads as an alarm.

## Typography

**Body Font:** Manrope (via `google_fonts`, Segoe UI as the platform fallback)

**Character:** one plain, slightly rounded sans for everything. The admin is an operating
tool, so it gives up the members app's Fraunces display serif. Hierarchy comes from size
and weight, not a second family.

### Hierarchy
- **Page title** (600, 20px, 1.25): the page name in the 64 px header (`titleLarge`).
- **Section title** (700, 15px, 1.3): card and panel headings, table header cells
  (`titleSmall`).
- **Body** (500, 14px, 1.4): table cells, form fields, search input (`bodyMedium`).
- **Meta** (500, 13px, 1.35): counts ("7 items"), dates, helper text (`bodySmall`).
- **Overline** (600, 11px, 0.08em, uppercase): rail group labels (OVERVIEW, BROADCAST…)
  (`labelSmall`).
- **Button** (800 in the theme, 600–700 where a control needs to sit quieter, 16px)
  (`labelLarge`).

### Named Rules
**The Plain-Words Rule.** Sentence case everywhere ("Sort order", "Add day", "Save
changes"). Dates are written out ("30 Nov 2026" via `fullDate`), and media titles drop
their file extension (`mediaTitle`).

## Layout

- **Frame:** a fixed 248 px olive rail on the left, and to its right a 64 px header (page
  title, and the date on the right) over the page body. The window is desktop-only; there
  is no phone layout.
- **Spacing:** a 4-based scale (`AppSpacing`: 4, 8, 12, 16, 20, 24, 32). Page gutters are
  20–24 px; gaps inside a card or between controls are 8–12 px.
- **Tables fill the width.** Labelled columns share spare width (`flex` 1 by default);
  fixed columns such as the checkbox, "Day" or actions take `flex: 0` and stay tight.
- **Toolbars sit inside the table card:** count on the left of the primary action, search
  (320 × 40) on the left. Page-level actions go in the toolbar, not floating above.
- **Master–detail** (Bible Study): a list column on the left with its own heading and
  compact action, and the detail table on the right headed "Days in ‹course›".
- **Tabs** (Live TV & 24/7) start-aligned with the page gutter, never centred.

## Elevation & Depth

Flat. Containers sit on the ground with a 1 px hairline border and no shadow; depth comes
from tonal steps (ivory → parchment → parchment-high). The faint `AppElevation` presets
(1–3 px offset, 3–6 % opacity) are kept for dialogs and menus only. In the Studio, depth
is the three console greys.

### Named Rules
**The Hairline-Not-Shadow Rule.** If a container needs separating, give it a `hairline`
border or a tonal step. Don't add a drop shadow.

## Shapes

Gently rounded, softer the bigger the object: 4 px on chart bars and tiny marks, 8 px on
fields, the search box, rail items and Studio controls, 10 px on the logo tile, 12 px on
table cards, 16 px on outlined buttons, and full pills on filled buttons, status chips and
the on-air pill.

## Components

### Buttons
- **Primary (filled):** olive pill, ivory label, 40 px high. One per view, in the
  toolbar where the thing it creates will appear.
- **Outlined:** for secondary creation next to a heading ("New course"). The theme's
  outlined button is touch-sized (48 px, 14 px vertical padding); in the admin, override it
  to `minimumSize: Size(0, 36)` with 12 × 4 padding so it sits on the heading line.
- **Text:** links in attention rows: `bodyMedium` 700, 32 px minimum height, vertically
  centred with the row text.
- **Row delete:** `RowDeleteButton`, a 20 px outline bin, `onSurfaceVariant` turning
  `error` on hover/focus with an 8 % error wash.

### Chips
- **Status chip** (`AdminStatusChip`): a small pill, the status's container colour behind
  its text colour ("Published", "Draft", "Live"). Always a word, never a dot alone.

### Cards / Containers
- **Table card** (`AdminDataTable`): 12 px corners, `hairline` border, ivory body, a
  parchment header band, row dividers in `hairline`. Its toolbar shows the item count and
  the primary action.
- **Dashboard cards:** the same hairline-and-ivory form. Charts size themselves; when a
  series is all zero the card collapses to a one-line empty note (what's missing, where it
  comes from) instead of an empty plot.

### Inputs / Fields
- **Field** (`AdminField`): 8 px outline in `border`, focus ring in `olive`.
- **Search:** 320 × 40, 20 px leading icon in a 40 × 40 box, `bodyMedium` text vertically
  centred, a short hint ("Search sermons").
- **Segmented buttons:** selected segment in `olive-container` / `on-olive-container`,
  `labelLarge` 600, `hairline` outline (set in `DesktopTheme`).

### Navigation
- **Rail:** `rail-olive` (or `rail-olive-dark` in dark mode), 248 px. Grouped under
  overline labels. Items are 40 px with 8 px corners; the active item gets an ivory 12 %
  wash, bold ivory label and lime icon; hover and keyboard focus get an ivory 8 % wash,
  and focus adds a lime outline. Every item is reachable with Tab and opens with
  Enter or Space. The signed-in user sits at
  the foot with a lime avatar disc.
- **Tabs:** Material tabs, start-aligned, sentence-case labels ("Live stream", "24/7
  channel", "Service times").

### Studio console (signature)
A dark production surface inside the light app. PVW monitor framed in `tally-preview`,
PGM in `tally-program`; an empty monitor says "No signal" with a camera-off icon, and never
shows a stale frame. Transition controls (Cut, Auto, fade length, FTB) sit between the
monitors. Camera tiles show their number, name and tier; a disconnected tile shows one
centred `link_off` icon and "Disconnected" in `studio-warn`. Paired controls (Show and
Hide) are the same width.

## Do's and Don'ts

### Do:
- **Do** take every colour from `AppColors` / the `ColorScheme`.
- **Do** put the primary action in the table toolbar beside the item count.
- **Do** keep fixed columns (`flex: 0`) tight and let labelled columns share the width.
- **Do** sort tables by their natural order on open (sort order, weekday then time).
- **Do** collapse empty charts to a one-line note that says where the data comes from.
- **Do** write sentence-case labels, full dates and media titles without extensions.
- **Do** format Dart at 120 columns (`dart format -l 120`).

### Don't:
- **Don't** hard-code hex values or dark-only tokens in a widget.
- **Don't** put lime on ivory, or use it as a fill behind text.
- **Don't** colour row actions red at rest.
- **Don't** add drop shadows to cards; use a hairline or a tonal step.
- **Don't** show "Live", "Healthy" or a number the system hasn't confirmed.
- **Don't** use the touch-sized theme buttons as-is in dense desktop rows.
- **Don't** centre tabs or toolbars; align them to the page gutter.
