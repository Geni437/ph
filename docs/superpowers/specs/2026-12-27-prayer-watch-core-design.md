# Awaken Prayer Watch, part 1: the watch (design)

Approved 2026-12-27:
- Direction: concept A, Night Watch.
- Screens: `docs/prayer-watch/screens.html`.
- Full proposal: `docs/prayer-watch/design-proposal.md`. Its design system, navigation and motion sections are binding here.

## Intent

A standalone Android app for the weekend prayer watch.
- The church office builds a weekend on the desktop admin and assigns every hour to a named member.
- When your hour comes, you pray live from your phone.
- Anyone signed in can listen and pray along, from any network.

Success means a whole weekend runs with no one at the church touching anything but the admin schedule.

## The four projects (in order)

1. **This spec:**
   - Schedule data and the admin module
   - The app shell with Today, Watch and Profile
   - Live prayer (listen, pray, ask to join)
   - Local reminders
2. Messages (separate spec).
3. Academy: courses, lessons, quizzes, certificates (separate spec).
4. Live classroom: teacher video with two-way audio, after a latency spike (separate spec).

In this spec, Academy and Messages tabs exist but show a plain "Coming soon" state. Today's Academy row is hidden until part 3.

## Goals
- The office can create a watch (title, start, end, slot length 30 or 60 minutes, focus text) and assign members to slots.
- Each slot holds prayer points that the member or the office can edit.
- Members sign in with their existing Awaken account (Supabase email/password, same project as the member app).
- Today and Watch match the approved screens, including the between-watches, offline/skeleton and not-assigned states.
- **Praying live:**
  - The pre-flight opens 10 minutes before the slot, with a mic check, a connection check and editable points.
  - **Go live** is enabled from slot start until slot end.
  - Mute and End my hour (with a confirm) are available while live.
  - The person praying steps through their points; listeners see the current point.
- **Listening:**
  - Audio keeps playing in the background with lock-screen controls.
  - The listener count is shown live.
  - **Amen** is a count only, seen by the person praying.
  - **Ask to join:** the person praying gets a quiet toast and taps "Let in". The joiner's mic is then mixed into the live audio until either side ends it.
  - Handover at the hour: the next person's details fade in. Listeners stay connected to the watch, not to one person.
- **Reminders** are scheduled on the phone: 10 minutes before your hour, and the watch opening. No push service.
- **The office sees** a live status in the admin module: live, not started (5 minutes after slot start), done.

## Non-goals (this spec)
- Messages, Academy, the classroom, and push notifications via Firebase (not approved).
- iOS.
- Recording or replay of prayers.
- Members swapping slots.

## Anti-goals
- Any new paid service, or any Supabase Realtime use. Live state runs on the church server.
- Any app screen that differs from the approved mockups without a reason recorded in the plan.
- Generic UI: card stacks, icon chips, emoji, gradients beyond the live-screen radial, rings for progress.

## Constraints
- **The church server** (PH/server/api, Fastify, its own Postgres) is reachable from outside only through the Cloudflare Tunnel: HTTPS and WebSocket, no UDP. It sits behind carrier-grade NAT.
- **Server deploys are done by the user on the server box.** Claude can't reach it, so the plan must end with deploy steps.
- **The existing live relay** takes signed RTMP publishes on the box and serves HLS at `LIVE_HLS_BASE`. `live_ingest.ts` already bridges WebSocket to FFmpeg to RTMP.
- **Supabase:**
  - Use `public.profiles` (display_name, role) and `public.is_admin(uid)`.
  - The next migration number is 00093.
  - Push schema with `tool/supabase_sql.mjs` (token in env, never printed).
  - The app reads with plain selects on open and refresh, never Realtime.
- **The server must accept Supabase user sessions.** It verifies the Supabase access token (JWT) locally, from the project's signing keys (JWKS, cached) or the JWT secret in its env. There must be no Supabase call per request.
- **Android only.**
  - Package `com.awakencity.prayerwatch`, app name "Awaken Prayer Watch".
  - New repo at `C:\Users\Mac\Desktop\AwakenPrayerWatch`, branch `prayer-watch-v1`.
  - Flutter, Riverpod 3, Material 3.
  - Fonts Newsreader and Instrument Sans, bundled (OFL).
  - One icon family: Lucide (`lucide_icons_flutter` or authored SVG).
- **Release builds** take `--dart-define-from-file=env/supabase.json` (gitignored, copied from Reach's env). Bump the version code each build. Keep one named APK on the Desktop.
- **Every app must work from any network.**

## Approaches considered (live audio)
1. **Phone sends PCM over WebSocket; the server encodes AAC and publishes RTMP to the existing relay; listeners play HLS.**
   - Reuses the relay, HLS and Cloudflare caching. Latency is about 3 to 6 seconds.
   - Bandwidth on the church upload barely grows with listeners.
2. **A WebSocket fan-out of Opus/PCM to every listener.**
   - Under 1 second of latency, but the church upload scales with listeners (about 32 kbps each).
   - Needs a custom low-latency player in Flutter.
3. **A self-hosted WebRTC media server (LiveKit or mediasoup).** Best quality, but it needs UDP or a TURN server reachable from outside. Impossible behind carrier-grade NAT without a paid relay.

**Picked: 1 for listeners. The person praying and an admitted joiner use direct WebSocket PCM to the server,** which mixes them with FFmpeg `amix` before publishing.

This is the proposal's plan. A 3 to 6 second delay is fine for listening along. "Ask to join" only needs the joiner to hear the person praying (from HLS, delayed) and be heard. The person praying hears the joiner directly over their own socket, the server sending them the joiner's PCM. Echo is avoided by not playing HLS to the person praying.

## Data model

**Supabase** (migration 00093_prayer_watch.sql):
- **`pw_watches`:** id, title, focus, starts_at, ends_at, slot_minutes (30 or 60), status (`draft` or `published`), created_by, timestamps.
- **`pw_slots`:** id, watch_id, starts_at, ends_at, member_id (a profile, nullable until assigned), unique (watch_id, starts_at).
- **`pw_prayer_points`:** id, slot_id, position, body (1 to 200 characters).
- **RLS:**
  - Any signed-in user can read published watches, their slots and points.
  - Only admins write watches and slots.
  - Points are written by admins or by the slot's own member.
- **Admin RPCs:** `pw_generate_slots(watch_id)` creates empty slots for the whole span, and is idempotent for unchanged spans. A watch with assigned slots can't change its span without a confirm, which deletes the affected slots.
- **Watch names come from the clock, not stored:** evening 18:00 to 21:00, midnight 21:00 to 00:00, cockcrow 00:00 to 03:00, morning 03:00 to 06:00. Hours outside 18:00 to 06:00 are "day".
  - Display labels in the app: "First watch" (evening), "Second watch", "Third watch", "Fourth watch".
  - The night line labels read Evening · Midnight · Cockcrow · Morning, as in the mockups.

**Server Postgres** (new table, `pw_sessions`): slot_id, started_at, ended_at, peak_listeners, amen_count. Written by the server for the office's status view and Profile stats.

**Profile stats** ("hours prayed", "watches kept") come from the server's `pw_sessions` for the member, through a small authenticated GET.

## Server (PH/server/api)
- **`src/pw/auth.ts`:** verifies the Supabase JWT. Config: `SUPABASE_URL` for JWKS, `SUPABASE_JWT_SECRET` as a fallback. Returns the user id; admin role is looked up via the Supabase REST on demand and cached for 5 minutes.
- **`src/pw/live.ts`:** handles the WebSocket upgrade on `/api/pw/live/:slotId`.
  - **Roles per connection:**
    - **`pray`:** the slot's member, inside the slot window.
    - **`join`:** admitted by the person praying.
    - **`listen`:** any signed-in user. Gets JSON events only; audio comes from HLS.
  - **Audio frames:** binary 16 kHz mono s16le.
  - **Events (JSON):** state {live, slotId, member, startedAt, listeners, amens, pointIndex}, amen, ask, admit, deny, point, end, handover.
  - **One FFmpeg per live slot.** It mixes the pray and join inputs, encodes AAC 48 kbps, and publishes to `rtmp://<relay>/live/pw-<watchId>`, signed like `live_ingest`.
  - **The HLS path is per watch, so listeners stay on one URL across handovers.**
  - A 20-second gap in pray audio ends the session as "dropped"; the member may reconnect and resume within the slot.
- **`src/routes/pw.ts`:**
  - `GET /api/pw/watch/:id/live`: current state and the HLS URL.
  - `GET /api/pw/me/stats`.
  - `GET /api/pw/watch/:id/status` (admin): per-slot live, not started or done.
- **Test scripts** go in `server/api/scripts/pw-*-test.mjs` against the PGlite dev DB, following the reach-*-test pattern, with FFmpeg stubbed by an env flag.

## Desktop admin (PH, lib/desktop_admin/modules/prayer_watch/)
- **A new nav entry, "Prayer Watch".** It sits beside the existing "Prayer" module, which is prayer requests and stays untouched.
- **Watch list:** draft and published.
- **Watch editor:** title, focus, start/end, slot length.
- **Slot grid** grouped by watch, with a member picker (search profiles by display name) and prayer points per slot.
- **Publish button.**
- **Live status panel:** polls `/status` every 15 seconds while open.
- Follows the admin DESIGN.md and existing module patterns (Riverpod, AppColors).

## App (C:\Users\Mac\Desktop\AwakenPrayerWatch)

Layers: `lib/data` (Supabase repos, server client), `lib/domain` (models, watch-name rules, slot state), `lib/ui` (theme, components, screens).

**Screens** (per the mockups):
- sign-in
- not-assigned
- Today (during and between watches, offline)
- Watch (day chips, slot rows: done/live/next/yours)
- Slot detail (that person's points)
- Pre-flight
- Mic-denied
- Live listener
- Live praying
- Reconnecting/handover
- Profile and Settings (notifications, appearance, sign out)
- Academy and Messages placeholders

**Theme:**
- Night tokens are always used on the Watch tab, live and pre-flight screens.
- Everything else follows the system light/dark setting.
- Tokens are exactly those in the proposal, as a ThemeExtension plus ColorScheme.

**Audio:**
- Capture: `record` (PCM16 stream, 16 kHz).
- Playback: `just_audio` + `just_audio_background` for the lock screen.
- Socket: `web_socket_channel`.

**Reminders:** `flutter_local_notifications`, rescheduled whenever the schedule loads.
- Exact alarms if permitted, otherwise inexact.
- The notification permission is asked after the member first views their assigned slot (moment of intent).

**Offline:** the last loaded watch is cached in shared_preferences JSON. Live needs a connection.

**Config:** `--dart-define`s for `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `PW_API_BASE`.

## States the builder must not invent
- **Slot unassigned:** the row reads "Not assigned" in faint text.
- **Live slot whose member hasn't started:** "Waiting for <first name>".
- **No published watch:** Today shows "No watch scheduled yet" and nothing else in that block. Drafts are never shown to members.
- **The member's own slot while someone else is live:** a normal "yours" row.

## Left to the builder
- Widget decomposition, file names inside the layers, test structure.
- FFmpeg argument details, within the stated formats.

## Verification
- `flutter analyze` clean and `flutter test` green.
- Golden screenshots of each mockup screen, at 360 and 412 widths, in both themes where the theme varies. Compare by eye against screens.html.
- Server scripts green against PGlite.
- On a real phone (S24), installed: sign in, view the schedule, pre-flight. Live audio end to end only after the user deploys the server; until then, a local server run on the PC (LAN) proves the pipeline.
