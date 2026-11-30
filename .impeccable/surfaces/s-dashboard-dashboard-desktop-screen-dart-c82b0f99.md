---
version: 1
slug: "s-dashboard-dashboard-desktop-screen-dart-c82b0f99"
primary_target: "lib/desktop_admin/modules/dashboard/dashboard_desktop_screen.dart"
related_targets: ["lib/desktop_admin/shell/desktop_shell_scaffold.dart"]
---

# Admin dashboard + shell (desktop)

Scope: the Windows desktop admin's Dashboard page and the shared app shell (sidebar, header, page frame). Other module pages inherit the new frame. Mode: Operate.

Audience/job: office team, leadership and the media team, one dashboard with a tab per role. Shows broadcast status, members and engagement, giving and finance, and the content pipeline. Real data only; empty states, never invented numbers.

Constraints: Awaken brand (olive primary, teal secondary, lime accent, ivory light ground, charcoal dark), light by default with a working dark mode, colours from the colour scheme, Flutter Material controls, existing providers (no new backend in this pass).

## Direction contract

THESIS: The dashboard is a status board first. Whether the church is on air, and where the chain is broken, is answered before anything else. It refuses the category default of a grid of identical stat tiles floating on a blank page.

OWN-WORLD: Ivory ground and a deep olive sidebar carrying the logo; olive primary, teal for broadcast and system information, lime only for "on" and live accents, and the theme's error colour for faults. Workhorse sans, numbers in tabular figures, 8-px rhythm, 12-px radius cards with hairline borders and no heavy shadows.

STORY: Staff open the app and know in two seconds whether the stream, TV, radio and server are healthy and what airs next. They pick their role's tab and act on the "Needs attention" items.

FIRST VIEWPORT: The sidebar on the left (olive, grouped nav). Across the top of the content, the broadcast chain strip (Phones → Studio → Server → Members / Facebook / YouTube, each a status node joined by a line) with the on-air pill on the right, and under it a row with TV now/next, radio and server. Then tabs: Overview, Office, Leadership, Media. Overview shows a row of KPI cards (members, new this week, giving this month, sermons this month), then a 2:1 split: the giving trend chart and the "Needs attention" list.

FORM: Status strip plus role tabs, the dealt lead (position 6 of 7 on my ordered list), seed: edcc19ef6e547b4d. Signature move: the broadcast chain drawn as a transit line, nodes lit by real status.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
