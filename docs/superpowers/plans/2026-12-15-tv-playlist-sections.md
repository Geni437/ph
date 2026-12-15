# TV Sections and Automatic Playlist Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** TV uploads go into sections and join a looping playlist that fills every minute not taken by a clock-time slot, shown on the guide's timeline.

**Architecture:** A pure planning function in `server/tv` lays the playlist end to end through the week's free time (from Sunday 00:00, channel timezone). The playout plays whatever the plan says is airing now; the TV status port serves the plan for a day, and the API proxies it to the admin. The guide draws plan blocks in the TV row's gaps; the library groups TV files by section, with an upload per section.

**Tech Stack:** Node/TypeScript (Fastify, pg, node:test via tsx), Postgres migration in `server/db/init`, Flutter/Riverpod desktop admin.

**Spec:** `docs/superpowers/specs/2026-12-15-tv-playlist-sections-design.md`

## Global Constraints

- TV only; radio and the members app are untouched.
- Clock-time slots keep priority over the playlist; priority order: scheduled → playlist → slate.
- Playlist video = `media_items.content_type = 'tv_filler'` with a `section_id`.
- Seed sections, in order: Sermons, Testimonies, Worship, Teachings, Announcements. Existing `tv_filler` items go into Announcements.
- Playlist order: section `sort_order`, then item `sort_order` (nulls last), then `created_at`. A new upload gets the section's max `sort_order` + 1.
- The playlist restarts at the top each Sunday 00:00 in `TV_TIMEZONE`.
- A cut playlist item is not resumed; the next item starts after the slot.
- Items with `duration_seconds` null are left out of the plan; scheduled programmes with null duration count as 30 minutes (matches the guide's `unknownLengthSeconds`).
- No per-request ffmpeg and no polling of live frames.
- DB migration file: `server/db/init/008_tv_sections.sql`. Server deploys go via the server machine's Claude session for the admin to approve.
- Admin release: bump the `pubspec.yaml` build number; one installer on the Desktop.

## Review Focus

- **Empty playlist** (no sections have ready, measured videos): the playout must fall to the slate, the plan endpoint must return `[]`, and the guide shows plain gaps. Test in Task 1 and Task 6.
- **A week with no clock-time slots at all:** the playlist loops through all 168 hours without error, and the plan for any day is contiguous. Test in Task 1.
- **A gap shorter than any item:** the item is cut at the gap's end, and after the slot the *next* item plays. Test in Task 1.
- **Deleting a non-empty section:** refused with a 409 and a readable message; the guide shows the message, not a crash. Test in Task 3.
- **A drop onto the TV row over playlist blocks:** it lands where the clock-time rules put it; playlist blocks never block or shift a drop. Test in Task 6.

---

### Task 1: The plan function (server/tv)

**Files:**
- Create: `server/tv/src/plan.ts`
- Test: `server/tv/src/plan.test.ts`
- Modify: `server/tv/package.json` (script `"test": "node --import tsx --test src/*.test.ts"`)

**Interfaces:**
- Produces:
  ```ts
  export interface PlaylistItem { mediaItemId: string; title: string; sectionId: string | null; sectionName: string | null; durationSeconds: number }
  export interface Busy { startMs: number; endMs: number }
  export interface PlanBlock { mediaItemId: string; title: string; sectionId: string | null; sectionName: string | null; startMs: number; endMs: number }
  /** Blocks overlapping [fromMs, toMs), laid from weekStartMs through the free time between busy spans. */
  export function planPlaylist(weekStartMs: number, busy: Busy[], items: PlaylistItem[], fromMs: number, toMs: number): PlanBlock[]
  ```

Algorithm: sort and merge `busy`. Cursor = `weekStartMs`, index = 0. For each free gap from the cursor on: lay `items[index % n]` from the gap start; if it ends after the gap's end, emit it cut at the gap's end; index++ either way; continue until the gap is full. Stop once the cursor passes `toMs`. Emit only blocks overlapping `[fromMs, toMs)`. With no items, return `[]`. The window may extend past the week's end: keep walking (the next week restarts only for callers who pass the next week's start).

- [ ] **Step 1: Write the failing tests** (node:test + assert/strict), with `H = 3600_000`:
  - `lays items end to end and loops`: items A (60 s) and B (120 s), no busy, window [0, 360 s) → starts `[0, 60, 180, 240]` s, ids `A, B, A, B`.
  - `a slot cuts an item and the next one plays after it`: A 600 s, B 600 s, busy [300 s, 900 s) → blocks A [0, 300), B [900, 1500).
  - `free time only`: busy [0, 1H) → the first block starts at 1H.
  - `no items gives no blocks`: → `[]`.
  - `a whole week with no slots is contiguous`: one 1800 s item, window [6 days, 7 days) → every block's start equals the previous block's end; count 48.
  - `window clips`: blocks overlapping the window only, unclipped (the caller sees real start and end).
- [ ] **Step 2: Run `npm test` in `server/tv`.** Expected: FAIL, module not found.
- [ ] **Step 3: Implement `planPlaylist` in `server/tv/src/plan.ts`.**
- [ ] **Step 4: Run `npm test`.** Expected: all pass.
- [ ] **Step 5: Commit** `server/tv/src/plan.ts server/tv/src/plan.test.ts server/tv/package.json` with message "TV: plan the playlist through the week's free time".

### Task 2: Migration and the playout follows the plan

**Files:**
- Create: `server/db/init/008_tv_sections.sql`
- Modify: `server/tv/src/schedule.ts` (replace `loadFiller` with `loadPlaylist`; add `loadWeekWindow`)
- Modify: `server/tv/src/index.ts` (`choose` uses the plan; add `GET /plan`)
- Test: `server/tv/scripts/playlist-test.mjs`

**Interfaces:**
- Consumes: `planPlaylist`, `PlaylistItem`, `Busy`, `PlanBlock` (Task 1).
- Produces:
  - Table `tv_sections (id uuid pk default gen_random_uuid(), name text not null, sort_order integer not null, created_at timestamptz default now())`; column `media_items.section_id uuid references tv_sections(id) on delete restrict`; index on `section_id`. Seed the five sections (sort_order 1–5) only when the table is empty; set `section_id` to Announcements for existing `tv_filler` rows with null `section_id`.
  - `loadPlaylist(): Promise<(PlaylistItem & { absolutePath: string })[]>`: ready `tv_filler` rows with a file and a duration, joined to `tv_sections`, in the Global Constraints order (section nulls last).
  - `loadWeekWindow(now: Date): Promise<{ weekStartMs: number; busy: Busy[] }>`: Sunday 00:00 of `now`'s week in `config.timezone` (via Postgres, like `loadOccurrences`), and busy spans for scheduled occurrences from the day before the week start through 8 days after it. Each span: [start, min(start + duration, next start)], with null duration = 1800 s.
  - TV status port: `GET /plan?day=YYYY-MM-DD` → `PlanBlock[]` serialised as `{ mediaItemId, title, sectionId, sectionName, startsAt, endsAt }` (ISO), for that local day [00:00, next 00:00) in `config.timezone`. Bad or missing `day` → 400.

`choose(now)`: the scheduled branch is unchanged. Otherwise, take the plan block containing `now`. If found and `inspect()` passes: seek = now − start when more than `JOIN_LATE_TOLERANCE_S`, else 0; `maxSeconds` = min(block end − now, until the next scheduled start). A block whose file fails `inspect` is skipped for its span (slate until its end). No block → the slate, as today. Remove `fillerIndex`. Keep `kind: 'filler'` in `/status` for compatibility.

- [ ] **Step 1: Write `server/tv/scripts/playlist-test.mjs`** against a dev stack (dev-db with migrations, TV service started with `TV_TIMEZONE=Africa/Johannesburg`). It inserts two sections' items (30 s and 45 s clips from `server/api/scripts` fixtures, statuses ready, durations set). Checks:
  - `GET /plan?day=<today>` returns blocks that are contiguous where there are no slots, alternating in playlist order.
  - The seeded section names are exactly the five, in order.
  - An existing `tv_filler` row lands in Announcements after the migration.
  - `GET /plan?day=nonsense` → 400.
  - With all playlist rows deleted, `/plan` → `[]` and `/status` shows `kind: 'slate'` within 70 s.
- [ ] **Step 2: Run it.** Expected: FAIL (no `/plan`, no table).
- [ ] **Step 3: Write the migration and implement `loadPlaylist`, `loadWeekWindow`, the new `choose` branch and `GET /plan`.**
- [ ] **Step 4: Run the script, plus `npm test` and `npm run build` in `server/tv`.** Expected: all pass.
- [ ] **Step 5: Commit** with message "TV: sections, and the playout follows the playlist plan".

### Task 3: API: sections, uploads into a section, the plan proxy

**Files:**
- Create: `server/api/src/routes/tv_sections.ts`, `server/api/src/db/tv_sections.ts`
- Modify: `server/api/src/routes/media.ts`, `server/api/src/db/media_items.ts`, `server/api/src/config.ts` (`tvStatusUrl = process.env.TV_STATUS_URL ?? 'http://127.0.0.1:8004'`), the API's route registration
- Test: `server/api/scripts/sections-test.mjs`

**Interfaces:**
- Produces (writes require `rejectUnlessAuthorized`):
  - `GET /api/tv/sections` → `[{ id, name, sort_order, item_count }]` in order.
  - `POST /api/tv/sections { name }` → 201 (appended last). Empty or whitespace name → 400.
  - `PATCH /api/tv/sections/:id { name }` → 200.
  - `PUT /api/tv/sections/order { ids }` → 204.
  - `DELETE /api/tv/sections/:id` → 204, or 409 `{ error: 'Move or delete the videos in this section first' }` when it has items.
  - `POST /api/media` accepts `sectionId` (uuid of an existing section, else 400). When given, the item is created with `content_type = 'tv_filler'` and `sort_order` = section max + 1.
  - `PATCH /api/media/:id` accepts `sectionId`: moves the item to the end of that section and sets `tv_filler`.
  - `GET /api/tv/plan?day=YYYY-MM-DD` → proxies `GET {tvStatusUrl}/plan?day=`; TV unreachable → 503 `{ error: 'The TV channel isn't running' }`.
  - Media JSON now includes `section_id`.

- [ ] **Step 1: Write `sections-test.mjs`** (style of `guide-test.mjs`). Checks:
  - Lists the five seeded sections in order.
  - Creates, renames and reorders a section.
  - Refuses a blank name with a 400.
  - An upload record with `sectionId` comes back as `tv_filler` with `sort_order` one past the section's last.
  - A second upload follows it.
  - Moving an item to another section puts it last there.
  - Deleting a section with items → 409 with the message; deleting an empty one → 204.
  - `/api/tv/plan?day=` with the TV service down → 503.
- [ ] **Step 2: Run it.** Expected: FAIL.
- [ ] **Step 3: Implement the routes and DB helpers.**
- [ ] **Step 4: Run it, plus `guide-test.mjs` (regression) and `npm run build`.** Expected: all pass.
- [ ] **Step 5: Commit** with message "API: TV sections, uploads into a section, the playlist plan".

### Task 4: Dart data layer

**Files:**
- Modify: `lib/features/live_church/domain/entities/tv_channel.dart` (add `MediaServerItem.sectionId`; new `TvSection`, `PlaylistBlock`)
- Modify: `lib/features/live_church/data/datasources/media_server_remote_datasource.dart`
- Modify: `lib/features/live_church/presentation/providers/media_server_provider.dart` (+ codegen)
- Test: `test/features/live_church/tv_sections_datasource_test.dart`

**Interfaces:**
- Produces:
  ```dart
  class TvSection { final String id; final String name; final int sortOrder; final int itemCount; factory TvSection.fromJson(Map<String, dynamic>) }
  class PlaylistBlock { final String mediaItemId; final String title; final String? sectionId; final String? sectionName; final DateTime startsAt; final DateTime endsAt; factory PlaylistBlock.fromJson(...) }  // times parsed .toLocal()
  // MediaServerRemoteDataSource:
  Future<List<TvSection>> fetchTvSections();
  Future<TvSection> createTvSection(String name);
  Future<void> renameTvSection(String id, String name);
  Future<void> setTvSectionOrder(List<String> ids);
  Future<void> deleteTvSection(String id);           // DioException 409 surfaces as-is
  Future<List<PlaylistBlock>> fetchTvPlan(DateTime day);  // day → ymd
  // existing, extended:
  uploadMedia({..., String? sectionId})              // sends sectionId on create
  updateMediaItem(id, {..., String? sectionId})
  // providers:
  tvSectionsProvider            // FutureProvider<List<TvSection>>
  tvPlanProvider(DateTime day)  // family, keyed by local date
  ```
  `startMediaUploads(..., String? sectionId)` passes it through and, on each success, invalidates `mediaServerItemsProvider`, `tvSectionsProvider` and `tvPlanProvider`.

- [ ] **Step 1: Write the tests.**
  - `TvSection.fromJson` parses `{id, name, sort_order, item_count}`.
  - `PlaylistBlock.fromJson` parses ISO times to local time.
  - `MediaServerItem.fromJson` reads `section_id`, null when absent.
  - With a Dio mock adapter (as other datasource tests do; if none exist, use `DioAdapter` from the existing dev deps or a hand-written `HttpClientAdapter`): `fetchTvPlan(DateTime(2026,12,15))` requests `/api/tv/plan?day=2026-12-15`.
- [ ] **Step 2: Run `flutter test test/features/live_church/tv_sections_datasource_test.dart`.** Expected: FAIL.
- [ ] **Step 3: Implement; run `dart run build_runner build --delete-conflicting-outputs`.**
- [ ] **Step 4: Run the test and `flutter analyze lib/features/live_church`.** Expected: pass, no new issues.
- [ ] **Step 5: Commit** with message "Data: TV sections and the playlist plan".

### Task 5: Guide model: playlist blocks

**Files:**
- Modify: `lib/desktop_admin/modules/guide/guide_model.dart`
- Test: `test/desktop_admin/guide/guide_model_test.dart`

**Interfaces:**
- Consumes: `PlaylistBlock` (Task 4).
- Produces: `GuideBlock` gains `final bool playlist` (default false) and `final String? sectionName`. New `List<GuideBlock> playlistBlocksForDay(DateTime day, List<PlaylistBlock> plan)` (seconds from the day's local midnight; ids `'pl:<mediaItemId>:<startSecond>'`; `lengthKnown: true`; `weekly: false`). `placeStart` ignores blocks with `playlist == true`.

- [ ] **Step 1: Write the failing tests.**
  - A plan block 14:03:10–14:05:00 local maps to `startSecond == at(14,3,10)` and `lengthSeconds == 110`, carrying `sectionName`.
  - `placeStart(at(14,4), 60, [playlistBlock])` returns `at(14,4)`: playlist blocks don't push drops.
- [ ] **Step 2: Run `flutter test test/desktop_admin/guide/guide_model_test.dart`.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run it.** Expected: all pass (old tests too).
- [ ] **Step 5: Commit** with message "Guide model: playlist blocks".

### Task 6: Guide UI: timeline, running order, sectioned library

**Files:**
- Modify: `lib/desktop_admin/modules/guide/programme_guide.dart`
- Modify: `lib/desktop_admin/widgets/media_item_actions.dart` (wherever `MediaItemActions` lives: add "Move to section…" for `tv_filler` items)
- Modify: `lib/desktop_admin/widgets/media_upload_status.dart` (`sectionId` pass-through from Task 4)
- Test: `test/desktop_admin/guide/programme_guide_test.dart` (extend `_FakeMediaServer` with sections and plan)

**Behaviour:**
- **TV row:** clock-time blocks render as today. Playlist blocks for the shown day (`tvPlanProvider(day)`) render underneath them in the gaps: muted fill, a diagonal-hatch or lower-contrast style per DESIGN.md's control-room palette, the title, and the section name as the second line. They aren't draggable or resizable, and have no "Take off". Tapping one selects it: the detail bar shows the title, section and times, plus "Show in library", which scrolls the library to it.
- **Running order:** it includes playlist blocks with "Playlist · <section>" in the Repeats column. Consecutive repeats are left as they are.
- **Library, TV tab:** one group per section, in order. Each header shows the name and count, an Upload button (uploads into that section) and a ⋯ menu (Rename, Move up, Move down, Delete). Delete shows the server's 409 message as an error toast. There's a "+ New section" button at the bottom, then the "Fixed-time programmes" group (non-`tv_filler` items) with today's upload button and drag-to-timeline. Playlist items are not draggable onto the timeline; instead they reorder by dragging within their section (saved with `setMediaOrder` over that section's ids). Search filters all groups (reordering is off while searching).
- Refresh the plan after an upload, move, reorder or delete (provider invalidation from Task 4).
- **Preview:** when the on-air TV moment is a playlist block, the preview shows that item's thumbnail (same `thumbnailUrl`). This replaces "Filler between programmes", which remains only when there is no block.

- [ ] **Step 1: Write the failing widget tests.**
  - Playlist blocks from the fake plan appear on the TV row (find by tooltip with the title) and in the running order with "Playlist · Sermons".
  - The library shows section headers "Sermons" and "Testimonies" with their files under them, plus "Fixed-time programmes".
  - Uploading from the Sermons header calls the fake with `sectionId` = the Sermons id (stub the file picker as the existing upload test does, or call the header's upload callback directly).
  - Dragging a fixed-time programme onto a spot covered only by playlist blocks creates the entry at that exact minute.
  - "Delete" on a non-empty section shows the toast "Move or delete the videos in this section first".
  - The screenshot test still writes `guide_1600.png`. Look at it: playlist blocks must read as clearly secondary to clock-time slots.
- [ ] **Step 2: Run `flutter test test/desktop_admin/guide`.** Expected: new tests FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run `flutter test test/desktop_admin/guide` and `flutter analyze lib/desktop_admin test/desktop_admin`.** Expected: all pass, no new issues. Check the screenshot.
- [ ] **Step 5: Commit** with message "Guide: sectioned library and the playlist on the timeline".

### Task 7: Deploy and release

- [ ] **Step 1: Server.** Push the branch. Send the server's Claude session (the "README.md" session) the deploy instruction for the admin to approve there:
  1. In `C:\KingdomMedia\ph`, run `git fetch && git merge --ff-only origin/radio-sound-studio`.
  2. Apply `008_tv_sections.sql` to the media DB.
  3. Build api and tv, then restart KingdomMediaAPI and KingdomTV.
  4. Check `curl localhost:8004/plan?day=<today>` and `GET /api/tv/sections`.
- [ ] **Step 2: Verify live.**
  - `GET https://media-api.kingdomplatformchurch.site/api/tv/sections` lists the five sections.
  - `/api/tv/plan?day=<today>` returns blocks.
  - A 12 s capture of the public TV HLS has picture and sound.
- [ ] **Step 3: Admin.** Bump `pubspec.yaml` to the next build number. Build with the installer recipe (flutter build windows `&&` ISCC from PowerShell). Replace the Desktop installer. Commit "Release: admin 1.0.0+N with TV sections and the playlist".
