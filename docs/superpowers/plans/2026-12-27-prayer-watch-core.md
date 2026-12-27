# Prayer Watch Part 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship the weekend prayer watch end to end:
- The schedule in Supabase.
- An admin module that builds and assigns watches.
- Live prayer audio through the church server.
- A new Android app (Today, Watch, live listen/pray, Profile, reminders) matching the approved Night Watch screens.

**Architecture:**
- **Supabase** holds watches, slots and prayer points (read with plain selects, never Realtime).
- **The church server** (PH/server/api, Fastify + ws + its own Postgres) verifies Supabase sessions and runs one live session per watch.
  - It mixes the person praying and an admitted joiner in Node.
  - It pipes PCM into FFmpeg, which publishes signed RTMP to the existing relay. Listeners play the relay's HLS.
- **The app** is a new Flutter repo with data/domain/ui layers and Riverpod 3.

**Tech Stack:**
- Flutter 3 / Dart 3.11, Riverpod 3, supabase_flutter, record, just_audio + just_audio_background, flutter_pcm_sound, web_socket_channel, flutter_local_notifications, shared_preferences.
- Node 22, Fastify 5, ws, pg, PGlite dev DB.
- Supabase Postgres.

**Spec:** `docs/superpowers/specs/2026-12-27-prayer-watch-core-design.md`. The visual reference is `docs/prayer-watch/screens.html`; tokens are in `docs/prayer-watch/design-proposal.md` §2.

## Global Constraints

- **Android only.**
  - Package `com.awakencity.prayerwatch`, label "Awaken Prayer Watch".
  - Repo `C:\Users\Mac\Desktop\AwakenPrayerWatch`, branch `prayer-watch-v1`.
  - PH work stays on PH's current branch (`radio-sound-studio`).
- **No Supabase Realtime, no Firebase, no paid or new third-party service.** Fonts are bundled, never fetched at runtime.
- **Night tokens (dark / light):**
  - background #0E1A2B/#F6F1E7
  - surface #18283E/#EDE6D8
  - surface2 #22324A/#E2D9C8
  - text-primary #F3EDE1/#14202F
  - text-secondary #A9B2BF/#5A6372
  - faint #7F8A9A/#7A8290
  - lamp #D8B46A/#8A6A28
  - on-lamp #0E1A2B/#F6F1E7
  - yours #8FA89A/#4D6B5C
  - hairline #1F2E44/#DCD3C3
  - danger #E07A5F/#A63D2A
- **Theme scope:** Watch tab, pre-flight and live screens always use the dark tokens; everything else follows the system theme.
- **Type:** Newsreader 500 for display (44, timer only) and titles (28 screen, 22 section). Instrument Sans for body (16) and labels (14 / 12.5). Chrome labels are capped at 1.3x text scale.
- **Shape and space:** spacing 4·8·12·16·20·24·32·48, screen edge 20. Radius 8 inputs, 12 sheets/media, fully round for buttons and avatars. Touch targets ≥48dp; primary actions 56–64dp.
- **One icon family:** Lucide. No emoji, no em-dashes in UI strings, no card stacks, no progress rings.
- **Watch names** are computed from the local clock:
  - 18–21 First watch (night-line label "Evening")
  - 21–24 Second ("Midnight")
  - 00–03 Third ("Cockcrow")
  - 03–06 Fourth ("Morning")
  - otherwise "Day"
- **Live audio:** 16 kHz mono s16le frames of 20 ms (640 bytes) over WebSocket. AAC 48 kbps published to `rtmp://<LIVE_RTMP_LOCAL>/live/pw-<watchId>`, signed with `signPublish`. The HLS URL is `${LIVE_HLS_BASE}/live/pw-<watchId>/index.m3u8`.
- **Drop rule:** no pray audio for 20 s ends the session as `dropped`; the member may reconnect within the slot window.
- **Status rule:** "not started" when no session exists 5 minutes after the slot starts.
- **Secrets:** never print or commit `env/supabase.json`, `env/supabase_lincoln.json`, keystores, `key.properties`, `start-api.bat`.
- **Commits** end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Don't push.
- **Release build:** `JAVA_HOME="C:/Program Files/Android/Android Studio/jbr" flutter build apk --release --dart-define-from-file=env/supabase.json`. Bump the version code each build. Leave one named APK on the Desktop.

## Review Focus

1. **A member's phone sleeps or loses signal mid-hour.** The session must survive gaps under 20 s, and a reconnect within the slot must resume the same session, not start a second one or a second FFmpeg. Test in Task 4.
2. **Two devices signed in as the same member both try to pray.** Only the newest pray socket stays; the older one gets `{type:"replaced"}` and closes. Test in Task 4.
3. **A watch spanning midnight, and slots that cross the 06:00/18:00 boundaries.** Grouping and watch names must use each slot's own local start hour. Test in Task 6.
4. **Expired or garbage Supabase token on the WebSocket.** Refuse with 401 before upgrade, never crash the API. Test in Task 2.
5. **The office edits a published watch's span after assigning people.** `pw_generate_slots` must not silently delete assigned slots: it raises unless `p_confirm` is true. Test in Task 1.

---

### Task 1: Supabase schema (00093)

**Files:**
- Create: `PH/supabase/migrations/00093_prayer_watch.sql`
- Create: `PH/supabase/tests/prayer_watch_check.sql` (verification queries, run after push)

**Interfaces:**
- Produces:
  - tables `pw_watches(id uuid, title text, focus text, starts_at timestamptz, ends_at timestamptz, slot_minutes int check in (30,60), status text check in ('draft','published'), created_by uuid, created_at, updated_at)`
  - `pw_slots(id uuid, watch_id uuid fk cascade, starts_at, ends_at, member_id uuid null fk profiles, unique(watch_id, starts_at))`
  - `pw_prayer_points(id uuid, slot_id uuid fk cascade, position int, body text check length 1..200)`
  - RPC `pw_generate_slots(p_watch uuid, p_confirm boolean default false) returns int` (the number of slots after the call)

- [ ] **Step 1: Write `prayer_watch_check.sql`.** In one transaction:
  - As admin (set `request.jwt.claims`), insert a draft watch Fri 18:00 to Sun 06:00 with 60-minute slots.
  - Call `pw_generate_slots` → expect 36.
  - Assign a member to slot 1.
  - Shorten the span to end Sun 05:00 and call `pw_generate_slots(id)` → expect error `assigned slots would be removed`.
  - Call it with `p_confirm => true` → expect 35.
  - As a plain member: select a draft watch → 0 rows; insert into pw_slots → RLS error. As the slot's member: insert a point → ok.
  - `rollback`.
- [ ] **Step 2: Run it before the migration** with `node tool/supabase_sql.mjs supabase/tests/prayer_watch_check.sql`. Expected: FAIL, relation `pw_watches` does not exist.
- [ ] **Step 3: Write the migration.**
  - RLS:
    - Select for `authenticated` where the watch is published, or `is_admin(auth.uid())`.
    - Writes on watches/slots only for `is_admin`.
    - Points writable by `is_admin` or the slot's `member_id = auth.uid()`.
  - `pw_generate_slots`:
    - Security definer; checks `is_admin`.
    - Inserts missing slots on `slot_minutes` steps over [starts_at, ends_at); deletes slots outside the span.
    - Raises `assigned slots would be removed` if any deleted slot has `member_id` and not `p_confirm`.
  - `updated_at` trigger.
  - Indexes on `pw_slots(watch_id, starts_at)` and `pw_slots(member_id)`.
- [ ] **Step 4: Push the migration and re-run the check.** `node tool/supabase_sql.mjs supabase/migrations/00093_prayer_watch.sql`, then the check file. Expected: every assertion passes and nothing persists (rollback).
- [ ] **Step 5: Commit** both files (PH).

### Task 2: Server: Supabase session verification and the pw table

**Files:**
- Create: `PH/server/db/init/012_prayer_watch.sql`. Table `pw_sessions(id bigserial, watch_id uuid, slot_id uuid, member_id uuid, started_at timestamptz, ended_at timestamptz null, end_reason text null check in ('ended','dropped','handover','replaced'), peak_listeners int default 0, amen_count int default 0)`, with a unique partial index on `slot_id where ended_at is null`.
- Create: `PH/server/api/src/pw/auth.ts`
- Modify: `PH/server/api/src/config.ts`. Add `supabaseUrl` (SUPABASE_URL), `supabaseAnonKey` (SUPABASE_ANON_KEY), `pwTestJwtSecret` (PW_TEST_JWT_SECRET, honoured only when NODE_ENV=test).
- Test: `PH/server/api/scripts/pw-auth-test.mjs`

**Interfaces:**
- Produces `verifySupabaseToken(token: string): Promise<{ userId: string; exp: number } | null>`.
  - Order:
    1. In test mode, the HS256 test secret.
    2. The JWKS at `${supabaseUrl}/auth/v1/.well-known/jwks.json` (fetched once, refreshed hourly; ES256/RS256 via `node:crypto` `createPublicKey({format:'jwk'})`).
    3. Fallback: `GET ${supabaseUrl}/auth/v1/user` with the token, cached by token hash until `exp`.
  - Expired → null.
- Produces `bearerFrom(req: IncomingMessage | FastifyRequest): string | null`. Reads the `Authorization` header or the `access_token` query param, which is used for the WebSocket.
- Produces `isAdmin(userId: string, token: string): Promise<boolean>`. A Supabase REST `profiles?id=eq.<id>&select=role` with the user's token, cached 5 minutes. In test mode it reads the `PW_TEST_ADMINS` comma list.

- [ ] **Step 1: Write `pw-auth-test.mjs`** (the reach-*-test pattern). It signs HS256 tokens with `PW_TEST_JWT_SECRET` and calls `GET /api/pw/me/stats`:
  - valid → 200 `{hoursPrayed:0, watchesKept:0}`
  - expired → 401
  - garbage → 401
  - missing → 401
- [ ] **Step 2: Run it.** Expected: FAIL with 404 (the route doesn't exist yet).
- [ ] **Step 3: Implement `auth.ts`, the config fields and `012_prayer_watch.sql`.** Add a minimal `src/routes/pw.ts` exposing only `GET /api/pw/me/stats`: hours = sum(ended_at − started_at) where end_reason in ('ended','handover'), in hours to one decimal; watchesKept = count of distinct watch_id. Register it in `index.ts`.
- [ ] **Step 4: Run it.** `npm run dev:db`, then the API with `NODE_ENV=test PW_TEST_JWT_SECRET=test-secret`, then `node scripts/pw-auth-test.mjs`. Expected: all `ok`.
- [ ] **Step 5: Commit** (PH).

### Task 3: Server: slot lookup and the status routes

**Files:**
- Create: `PH/server/api/src/pw/slots.ts`
- Modify: `PH/server/api/src/routes/pw.ts`
- Test: `PH/server/api/scripts/pw-routes-test.mjs`

**Interfaces:**
- Produces `type PwSlot = { id: string; watchId: string; startsAt: Date; endsAt: Date; memberId: string | null; memberName: string | null }`.
- Produces `getSlot(slotId: string, token: string): Promise<PwSlot | null>`. Supabase REST select `pw_slots` with `profiles(display_name)`, cached 60 s.
- Produces `getWatchSlots(watchId, token): Promise<PwSlot[]>`.
- In test mode, both read `PW_TEST_FIXTURE` (a JSON file path with `{slots:[...]}`).
- Routes:
  - `GET /api/pw/watch/:id/live` → `{ live: boolean, slotId, memberName, startedAt, listeners, amens, pointIndex, hlsUrl }` (hlsUrl null when no relay is configured)
  - `GET /api/pw/watch/:id/status` (admin only, else 403) → `{ slots: [{ slotId, state: 'upcoming'|'live'|'not_started'|'done'|'dropped' }] }`

- [ ] **Step 1: Write `pw-routes-test.mjs`** with a fixture of three slots (past, current, future) and a done session row for the past slot:
  - status as admin → `['done','not_started','upcoming']` (the current slot started 6 minutes ago, with no session)
  - status as member → 403
  - live → `{live:false}`
- [ ] **Step 2: Run it.** Expected: FAIL (404).
- [ ] **Step 3: Implement `slots.ts` and the routes.** The state rules:
  - live = an open session
  - done = an ended session with reason ended/handover
  - dropped = the last session dropped and the slot has passed
  - not_started = no session and now ≥ start+5min and now < end
  - upcoming = now < start+5min
  - a past slot with no session is also not_started
- [ ] **Step 4: Run it.** Expected: all `ok`.
- [ ] **Step 5: Commit.**

### Task 4: Server: the live session engine

**Files:**
- Create: `PH/server/api/src/pw/mix.ts` (pure)
- Create: `PH/server/api/src/pw/live.ts`
- Modify: `PH/server/api/src/index.ts`. Call `attachPwLive(server, log)`.
- Modify: `PH/server/api/src/live_ingest.ts`. Its upgrade handler refuses every non-matching path, so make it ignore `/api/pw/` paths and let `live.ts` handle them.
- Test: `PH/server/api/scripts/pw-live-test.mjs`, plus a unit check of `mixFrames` inside it.

**Interfaces:**
- `mixFrames(a: Int16Array | null, b: Int16Array | null): Int16Array`. Sums 320 samples with clipping to ±32767; null is treated as silence.
- WebSocket: `wss://<host>/api/pw/live/<slotId>?role=pray|join|listen&access_token=<jwt>`
  - Refused with 401 (bad token), 403 (`pray` by someone not the slot member, or outside [startsAt−10min, endsAt]), or 404 (unknown slot).
  - Before the slot starts, `pray` connects but its audio is ignored until startsAt.
- **Client → server JSON:** `{type:'amen'}`, `{type:'ask'}`, `{type:'admit', userId}`, `{type:'deny', userId}`, `{type:'point', index}`, `{type:'end'}`, `{type:'leave'}`.
- **Client → server binary:** 640-byte PCM frames, from pray, or from join once admitted.
- **Server → client JSON:**
  - `{type:'state', live, slotId, memberName, startedAt, listeners, amens, pointIndex}`, broadcast on every change and every 10 s
  - `{type:'ask', userId, name}` (to pray only)
  - `{type:'admitted'}` / `{type:'denied'}` (to the asker)
  - `{type:'replaced'}`
  - `{type:'ended', reason}`
  - `{type:'handover', next:{slotId, memberName}}`
- **Server → client binary:** join PCM forwarded to pray, and pray PCM forwarded to join.
- **Session keyed by watchId.**
  - On the first pray audio after startsAt, insert a `pw_sessions` row and start the publisher.
  - The publisher is `spawn(ffmpeg, ['-f','s16le','-ar','16000','-ac','1','-i','pipe:0','-c:a','aac','-b:a','48k','-f','flv', rtmpUrl])`, or a no-op sink when `PW_FFMPEG=stub`.
  - A 20 ms interval writes `mixFrames(nextPray, nextJoin)`.
  - Listener count = open listen + join sockets. `peak_listeners` and `amen_count` are updated on change.
  - **End conditions:**
    - `end` message → reason `ended`
    - 20 s without pray frames → `dropped`
    - `endsAt` reached → `handover`, with a `handover` event naming the next slot (from `getWatchSlots`). The publisher keeps running for 5 s for the crossfade, then stops unless the next member starts.
  - A reconnecting pray socket inside the window with an open session resumes it (same row, same publisher). A second pray socket replaces the first.

- [ ] **Step 1: Write `pw-live-test.mjs`** (with `PW_FFMPEG=stub` and a fixture slot running now):
  - `mixFrames` sums and clips.
  - A non-member `pray` → 403.
  - The member prays: send 10 frames → listener receives `state.live=true`, `listeners=1`.
  - The listener sends amen → pray sees `amens=1`.
  - The listener asks → pray gets `ask`. Pray admits → listener gets `admitted`; the listener's binary frames arrive at pray.
  - Close pray and reconnect within 2 s → same session id in the DB, a single open row.
  - Open a second pray socket → the first gets `replaced`.
  - Stop sending for `PW_DROP_MS` (env override, 1500 in test) → listener gets `ended{reason:'dropped'}`; the row has `end_reason='dropped'`.
  - A bad token on upgrade → 401 and the API is still healthy (`GET /api/media` 200).
- [ ] **Step 2: Run it.** Expected: FAIL (upgrade refused, 404).
- [ ] **Step 3: Implement `mix.ts`, `live.ts`, the `live_ingest.ts` path pass-through and the `index.ts` wiring.** The live session also feeds `GET /api/pw/watch/:id/live`.
- [ ] **Step 4: Run it, plus the existing `reach-connect-test.mjs` (to prove the ingest change broke nothing).** Expected: all `ok`.
- [ ] **Step 5: Commit.**

### Task 5: Desktop admin: Prayer Watch module

**Files:**
- Create: `PH/lib/desktop_admin/modules/prayer_watch/prayer_watch_repository.dart`
- Create: `PH/lib/desktop_admin/modules/prayer_watch/prayer_watch_screen.dart`
- Create: `PH/lib/desktop_admin/modules/prayer_watch/watch_editor.dart`
- Create: `PH/lib/desktop_admin/modules/prayer_watch/slot_grid.dart`
- Modify: `PH/lib/desktop_admin/routing/desktop_admin_router.dart` (route `AdminRoutes.prayerWatch`, regenerate `.g.dart` if the router uses codegen)
- Modify: `PH/lib/desktop_admin/shell/desktop_nav_items.dart` (label "Prayer Watch", directly after "Prayer")
- Test: `PH/test/desktop_admin/prayer_watch_test.dart`

**Interfaces:**
- `PrayerWatchRepository`:
  - `listWatches()`
  - `saveWatch(PwWatchDraft)`
  - `generateSlots(String watchId, {bool confirm=false}) → Future<int>`. Throws `AssignedSlotsException` on the RPC message.
  - `assign(String slotId, String? memberId)`
  - `searchMembers(String q) → List<({String id, String name})>` (profiles `ilike` display_name, limit 20)
  - `savePoints(String slotId, List<String>)`
  - `publish(String watchId)`
  - `status(String watchId)`, the server `/status` with the admin's session token, using `PW_API_BASE` from the existing admin config pattern
- The screen polls status every 15 s only while mounted.

- [ ] **Step 1: Write widget tests with a fake repository:**
  - Create a watch → a slot grid of 36 rows grouped under "First watch … Fourth watch" and "Day".
  - Assign via picker → the row shows the name.
  - Shortening an assigned span shows a confirm dialog "3 assigned people will lose their hour".
  - Publish → status "Published".
  - Status chips render live / not started / done.
- [ ] **Step 2: Run them.** `flutter test test/desktop_admin/prayer_watch_test.dart`. Expected: FAIL (missing files).
- [ ] **Step 3: Implement** following the existing module patterns (`modules/events` as the closest model) and DESIGN.md.
- [ ] **Step 4: Run them, plus `flutter analyze`.** Expected: PASS, no issues.
- [ ] **Step 5: Commit** (PH).

### Task 6: App scaffold, theme and domain

**Files** (repo `C:\Users\Mac\Desktop\AwakenPrayerWatch`):
- Create: `flutter create --org com.awakencity --project-name awaken_prayer_watch --platforms android .`
  - Set `applicationId`/`namespace` to `com.awakencity.prayerwatch` and the label to "Awaken Prayer Watch".
  - `git init -b prayer-watch-v1`.
  - `.gitignore` adds `env/`, `*.jks`, `key.properties`.
- Create: `assets/fonts/` with Newsreader (400/500, italic 400) and InstrumentSans (400/500/600) TTFs from the google/fonts repo, plus OFL.txt.
- Create: `lib/ui/theme/pw_tokens.dart` (`PwTokens` ThemeExtension with the Global Constraints values, `.night` and `.day`)
- Create: `lib/ui/theme/pw_theme.dart` (`ThemeData pwTheme(Brightness)`, NavigationBar styled per the mockups)
- Create: `lib/domain/watch_names.dart`
- Create: `lib/domain/models.dart`
- Create: `lib/domain/slot_state.dart`
- Test: `test/domain/watch_names_test.dart`, `test/domain/slot_state_test.dart`

**Interfaces:**
- `enum NightWatch { first, second, third, fourth, day }`
- `NightWatch watchFor(DateTime localStart)`
- `String watchTitle(NightWatch)` → "First watch" … "Day"
- `String lineLabel(NightWatch)` → "Evening"/"Midnight"/"Cockcrow"/"Morning"/""
- `class Watch { id, title, focus, startsAt, endsAt, slotMinutes }`
- `class Slot { id, watchId, startsAt, endsAt, memberId, memberName, points: List<String> }`
- `enum SlotState { done, live, next, upcoming }`
- `SlotState slotState(Slot s, DateTime now, {required bool sessionLive})`
- `List<(NightWatch, List<Slot>)> groupByWatch(List<Slot>)`. Groups consecutive slots by their own watch, crossing midnight correctly.
- `double nightProgress(DateTime now)`. A 0..1 position on the 18:00→06:00 line for the lamp; 0 outside a watch.

- [ ] **Step 1: Write the tests:**
  - `watchFor` at 17:59 → day; 18:00 → first; 23:59 → second; 00:00 → third; 05:59 → fourth; 06:00 → day.
  - `groupByWatch` over Sat 22:00–Sun 04:00 → [second(2), third(3), fourth(1)].
  - `nightProgress` at 02:30 → 0.708 (±0.001).
  - `slotState` covers done/live/next/upcoming.
- [ ] **Step 2: Run them.** Expected: FAIL (missing).
- [ ] **Step 3: Implement.** Add the pubspec dependencies listed in Tech Stack; register the fonts in pubspec; set `minSdk` 23.
- [ ] **Step 4: Run `flutter test` and `flutter analyze`.** Expected: PASS, clean.
- [ ] **Step 5: Commit.**

### Task 7: App data layer: Supabase, server client, cache

**Files:**
- Create: `lib/data/config.dart` (`String.fromEnvironment` SUPABASE_URL, SUPABASE_ANON_KEY, PW_API_BASE)
- Create: `lib/data/watch_repository.dart`
- Create: `lib/data/schedule_cache.dart`
- Create: `lib/data/pw_api.dart`
- Create: `lib/data/live_socket.dart`
- Create: `lib/providers.dart`
- Test: `test/data/schedule_cache_test.dart`, `test/data/live_socket_test.dart`, `test/support/fakes.dart`

**Interfaces:**
- `abstract class WatchRepository { Future<Watch?> currentOrNext(); Future<List<Slot>> slots(String watchId); Future<void> savePoints(String slotId, List<String> points); }`. The Supabase impl uses published watches with `ends_at > now()` ordered by `starts_at`, limit 1.
- `ScheduleCache { Future<void> save(Watch, List<Slot>, DateTime at); Future<({Watch watch, List<Slot> slots, DateTime at})?> load(); }` (shared_preferences JSON)
- `PwApi { Future<LiveState> live(String watchId); Future<({double hours, int watches})> myStats(); }`
- `LiveSocket`:
  - `connect(slotId, role)`, `Stream<LiveEvent> events`, `sendPcm(Uint8List)`, `amen()`, `ask()`, `admit(userId)`, `deny(userId)`, `point(int)`, `end()`, `close()`
  - Reconnects with backoff 1, 2, 4, 8 s (max 8) while not closed by the user, emitting `LiveEvent.reconnecting` between attempts.
- `sealed class LiveEvent`: `StateEv`, `AskEv`, `Admitted`, `Denied`, `Replaced`, `Ended(reason)`, `Handover(next)`, `Reconnecting`, `PcmFrame(bytes)`
- Providers: `watchRepoProvider`, `scheduleProvider` (AsyncNotifier: loads, saves cache, falls back to cache with `offlineSince`), `liveStateProvider(watchId)` (polls `PwApi.live` every 15 s while Today is visible), `sessionProvider`.

- [ ] **Step 1: Write tests:**
  - The cache round-trips a watch and 3 slots.
  - The schedule provider with a throwing repo plus a saved cache yields data with `offlineSince` set.
  - `LiveSocket` against an in-test `HttpServer` WebSocket: parses state/ask/handover JSON into events; on server close it emits `Reconnecting`, then reconnects.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run them.** Expected: PASS.
- [ ] **Step 5: Commit.**

### Task 8: App shell, sign-in, Today, Watch, Profile

**Files:**
- Create: `lib/app.dart` (MaterialApp, theme per Global Constraints, auth gate)
- Create: `lib/ui/shell.dart` (4-tab NavigationBar: Today · Watch · Academy · Messages; Messages badge hidden in part 1)
- Create: `lib/ui/components/`: `night_line.dart`, `slot_row.dart`, `live_dot.dart`, `section.dart`, `skeleton.dart`, `banner.dart`, `avatar.dart`, `pw_button.dart`
- Create: `lib/ui/screens/`: `sign_in_screen.dart`, `today_screen.dart`, `watch_screen.dart`, `slot_detail_screen.dart`, `profile_screen.dart`, `settings_screen.dart`, `coming_soon_screen.dart`, `not_assigned_view.dart`
- Test: `test/ui/today_test.dart`, `test/ui/watch_test.dart`, `test/ui/sign_in_test.dart`, `test/ui/profile_test.dart`
- Test: `test_screens/screens_test.dart` (goldens at 360 and 412, written to the git-ignored `test_screens/goldens`)

**Interfaces:**
- Consumes the Task 6 domain and Task 7 providers.
- Copy is exactly as in screens.html: "PRAYING NOW · {n} listening", "Listen in", "Your watch", "Tonight's focus", "Next watch", "No watch scheduled yet", "You're offline. Showing the schedule from {HH:mm}.", "You're not on a watch team yet", "Not assigned", "Waiting for {first name}", "That password didn't match this email. Try again or reset it.".
- Sign-in uses `supabase.auth.signInWithPassword`. "Forgot password?" calls `resetPasswordForEmail` and shows "Check your email for a reset link."
- Profile shows hours prayed, watches kept, and certificates (0 in part 1, so hidden). Settings has Notifications, Appearance (system/light/dark, stored in prefs) and Sign out (with a confirm).

- [ ] **Step 1: Write the widget tests:**
  - Today with a live state shows the name headline, "Listen in" and the lamp at `nightProgress`.
  - Between watches shows "Next watch" and the resting lamp.
  - Offline shows the banner text and the cached own slot.
  - No watch shows "No watch scheduled yet".
  - Watch groups rows under the watch titles with done/live/next states and the member's own row in the yours colour.
  - Wrong password shows the error copy under the field.
  - Sign out asks to confirm.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement** against screens.html.
- [ ] **Step 4: Run the tests and generate goldens** (`flutter test test_screens --update-goldens`). Compare each golden by eye against the matching mockup frame and fix any differences.
- [ ] **Step 5: Commit.**

### Task 9: App live prayer: listen, pre-flight, pray, join

**Files:**
- Create: `lib/audio/listener_player.dart` (just_audio HLS + just_audio_background MediaItem "Awaken Prayer Watch" / member name)
- Create: `lib/audio/mic_stream.dart` (`record` PCM16 16 kHz mono stream → 640-byte frames)
- Create: `lib/audio/pcm_out.dart` (flutter_pcm_sound, used by pray to hear the joiner and by join to hear pray)
- Create: `lib/ui/components/voice_ring.dart`
- Create: `lib/ui/screens/live_listener_screen.dart`
- Create: `lib/ui/screens/preflight_screen.dart`
- Create: `lib/ui/screens/mic_denied_screen.dart`
- Create: `lib/ui/screens/live_pray_screen.dart`
- Modify: `android/app/src/main/AndroidManifest.xml` (RECORD_AUDIO, INTERNET, FOREGROUND_SERVICE, FOREGROUND_SERVICE_MEDIA_PLAYBACK, FOREGROUND_SERVICE_MICROPHONE, WAKE_LOCK, POST_NOTIFICATIONS, SCHEDULE_EXACT_ALARM; the just_audio_background service)
- Test: `test/ui/live_test.dart`, `test/audio/framer_test.dart`

**Interfaces:**
- `Stream<Uint8List> framesOf(Stream<Uint8List> raw)`. Re-chunks any byte stream into exact 640-byte frames.
- `VoiceRing(level: double 0..1)`. The level comes from frame RMS (pray: own mic; listener: a gentle 0.3–0.6 idle breathing, because HLS gives no level). It is still under reduced motion.
- **Pre-flight:**
  - Opens from 10 minutes before the slot; a mic level meter.
  - "Go live at HH:mm" is disabled until startsAt, then reads "Go live". It stays enabled until endsAt.
  - The points editor saves via `WatchRepository.savePoints`.
  - The mic permission is requested here; if denied, push MicDeniedScreen: "Open settings" → `openAppSettings()`; the second button reads "Ask the office to cover" and, in part 1, shows the line "Please call the church office so they can cover your hour." (No phone number is stored yet. Messages replaces this in part 2.)
- **Pray screen:** Mute (stops sending frames, sends nothing), End my hour (dialog "End your hour now? Listeners will hear the next person at {HH:mm}." → `end()`), Next point. The ask toast "{name} asks to join in prayer" offers "Let them in" and "Not now".
- **Listener screen:**
  - Shows the listener count, Amen (light haptic), Listening toggle (play/pause) and Ask to join.
  - Once admitted, the mic opens with a "You're joining · Leave" bar.
  - Reconnecting state copy is per the mockup.
  - The handover sheet "Coming up at {HH:mm}" shows for 5 s.
  - Closes with swipe-down or the chevron.

- [ ] **Step 1: Write tests:**
  - `framesOf` turns [1000, 300, 980] bytes into three 640-byte frames with a 0-byte remainder carried.
  - Pre-flight before start shows the disabled "Go live at 04:00"; at start it is enabled.
  - Listener receiving `StateEv(listeners: 37)` shows "LIVE · 37 listening".
  - `AskEv` on the pray screen shows the toast; tapping "Let them in" calls `admit`.
  - `Ended('dropped')` shows "The watch continues at {next}".
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run them, plus `flutter analyze`.** Expected: PASS, clean.
- [ ] **Step 5: Commit.**

### Task 10: Reminders

**Files:**
- Create: `lib/reminders/reminder_planner.dart` (pure)
- Create: `lib/reminders/reminder_service.dart`
- Test: `test/reminders/reminder_planner_test.dart`

**Interfaces:**
- `List<Reminder> planReminders({required Watch watch, required List<Slot> mine, required DateTime now})`. Gives:
  - one "Your hour starts in 10 minutes" at slot start − 10 min, per own slot
  - one "The watch has begun" at watch start
  - each only if in the future
- `class Reminder { int id; DateTime at; String title; String body; }`. The id is a stable hash of the slot id or watch id.
- `ReminderService.sync(List<Reminder>)` cancels the old ones and schedules the new, with exact alarms when `canScheduleExactNotifications`, otherwise inexact.
- The notification permission is requested the first time Today shows an assigned slot (once, remembered in prefs).

- [ ] **Step 1: Write tests:**
  - Two own slots plus the watch start in the future → 3 reminders at the right times.
  - A slot starting in 5 minutes → no reminder for it.
  - Ids are stable across calls.
- [ ] **Step 2: Run them.** Expected: FAIL.
- [ ] **Step 3: Implement.** Call `sync` after every successful schedule load.
- [ ] **Step 4: Run them.** Expected: PASS.
- [ ] **Step 5: Commit.**

### Task 11: Build, install, deploy notes

**Files:**
- Create: `AwakenPrayerWatch/env/supabase.json` (copied from AwakenReach/env/supabase.json, plus `PW_API_BASE` = the same public API host the member app uses; gitignored)
- Create: `AwakenPrayerWatch/android/key.properties` + keystore `prayerwatch.jks` (generated locally; gitignored; passwords stored only in `env/`)
- Create: `PH/docs/prayer-watch/DEPLOY.md`. The server steps for the user:
  - pull
  - `npm run build`
  - apply `db/init/012_prayer_watch.sql`
  - add `SUPABASE_URL` and `SUPABASE_ANON_KEY` to `start-api.bat`
  - confirm `LIVE_HLS_BASE` and `RTMP_PUBLISH_SECRET` are set
  - restart the API
  - a check URL: `GET /api/pw/watch/<id>/live`

- [ ] **Step 1: Run the full suites.** `flutter analyze && flutter test` in AwakenPrayerWatch and in PH; the PH server scripts. Expected: all green.
- [ ] **Step 2: Build the release** with the Global Constraints command at version `1.0.0+1`. Expected: an APK built.
- [ ] **Step 3: Install and smoke-test on the S24.** `adb -s R5CX12F0PYR install -r`, launch, sign in with the test admin account (env/test_admin.json), see Today. Copy the APK to `C:\Users\Mac\Desktop\Awaken Prayer Watch 1.0.0 (1).apk`.
- [ ] **Step 4: Prove the live pipeline locally.** Run the API on this PC with a local relay-less stub (`PW_FFMPEG=stub`), point a debug build's `PW_API_BASE` at the PC's LAN IP, and check that pray → listener events flow between the S24 and an emulator.
- [ ] **Step 5: Commit DEPLOY.md** (PH) and the app.
