# Awaken Prayer Watch: design proposal (first deliverable)

Status: for selection. Nothing gets built until a direction is approved.
Visual board: `concepts.html` (this folder). Open it in a browser.

## Decided so far

- **Slots:** the office builds each weekend watch on the desktop admin and assigns every slot to a named member. Members see their own assignments, and one person prays live at a time.
- **Classroom:** the teacher is on video, with two-way audio. Students raise a hand to speak and may turn on their camera while speaking.
- **Platform:** Android only, as a Flutter app.
- **No reference images.** The concepts come from the brief.
- **Skills:**
  - Taste (`mobile-taste`) led the creative direction.
  - UI/UX Pro Max supported it with its accessibility, touch and Flutter theming rules. Its stock church palette (gold with purple/blue) was dropped because the brief rules out purple.
  - `mobile-design-review` will do the quality checks, standing in for "Mobile App Studio".

## 1. Three concepts

| | A · Night Watch | B · Book of Hours | C · Signal |
|---|---|---|---|
| Idea | The weekend as one long night, kept in the four watches | The watch set like a printed order of prayer | A church on the air, all weekend |
| Base | Midnight navy, ivory text, gold used only for "live" | Ivory paper, charcoal ink, deep red rubrics, thin gold | Charcoal, ivory, gold signal, on-air red |
| Type | Newsreader + Instrument Sans | EB Garamond + Source Sans 3 | Archivo (wide) + IBM Plex Mono |
| Signature | A lamp moving along the line of the night; a ring that breathes with the voice | Red hour numerals, drop initials on prayer points | Full-width waveform, 36-hour strip |
| Best for | Night use, immersion, meaning | Older members, daytime reading | Energy, a media feel |

**Recommended: A, Night Watch.**
- Its structure comes from the watch itself: the night and its four watches.
- It's kind to eyes at 02:00.
- Gold has one job, marking "someone is praying now", so it never turns into decoration.
- It borrows two things only:
  - **B's ivory light theme,** for reading-heavy screens (lessons, chats).
  - **C's tabular numerals,** for every time and count.

## 2. Design system (Night Watch)

- **Colour tokens.** Semantic, light and dark: `background`, `surface`, `text-primary`, `text-secondary`, `lamp`, `yours`, `hairline`, `danger`.
  - The values are on the board.
  - Everything maps onto the Material 3 `ColorScheme` and `ThemeData` extensions. No hex values in screen files.
  - All text pairs meet 4.5:1 contrast (checked): ivory on navy 15:1, gold on navy 8.9:1, secondary text on navy 8.2:1, light-theme gold on ivory 4.5:1 (its floor, so it's used only at 14px semibold and up).
- **Theme.**
  - The Watch tab and the live screens are always night (dark).
  - Everything else follows the phone's setting.
  - Both themes ship.
- **Type.**
  - Newsreader for screen titles, section titles and the timer. Instrument Sans for everything else.
  - The fonts are bundled in the app, never fetched at runtime.
  - Body text scales freely. Button and bar labels are capped at 1.3x.
- **Spacing.** On a 4-point base: 4, 8, 12, 16, 20, 24, 32, 48. The screen edge is 20.
- **Shape.** Radius 8 for inputs, 12 for sheets and media, fully round for buttons, avatars and the play control.
- **Elevation.** Two levels. In dark mode depth comes from a lighter surface tone, not shadow.
- **Touch.** Minimum 48dp. Primary actions are 56 to 64dp and sit in the lower half of the screen.
- **Icons.** One family, Lucide outline at 1.75 stroke, 22dp. No emoji.
- **Grouping.** Whitespace and hairlines first. A card only for a self-contained tappable object (a course, a class). No screens built as card stacks.
- **Components.**
  - Lamp indicator (live dot)
  - Night line (the weekend timeline)
  - Voice ring (live audio visual)
  - Slot row (time, name, state)
  - Hour header (watch name)
  - Primary pill button, quiet text button
  - Course tile, lesson row
  - Chat bubble
  - Avatar (initials fallback)
  - Bottom sheet, inline banner (offline, error)
  - Skeleton rows

## 3. Navigation

```
tabs (4): Today · Watch · Academy · Messages      (native Material bar, always labelled)
Profile: avatar at the top right of Today → push   (no Settings tab; settings inside Profile)

(auth)/ sign-in, verify                             swapped on session
today            → live/[slot]  (full-screen, swipe-down or X to close)
                 → announcement/[id]
watch            → weekend/[id] → live/[slot]
                 → my-slot/[id]  → go-live (pre-flight: mic check, prayer points)
academy          → course/[id] → lesson/[id] → quiz/[id] → certificate/[id]
                 → class/[id]  (full-screen live classroom)
messages         → chat/[id]   → member/[id]
                 → new-chat (modal)
profile          → settings, notifications, certificates, edit-profile (modal)
sheets: listener list, prayer-point notes, class participants
deep links: /live/:slot, /class/:id, /chat/:id, /course/:id
android back: default everywhere; leaving go-live or class while live asks to confirm
max taps to the live prayer: 1 (from Today)
```

## 4. Screen by screen

Every data screen has skeleton, empty, error-with-retry, offline-banner and pull-to-refresh states. These are listed only where they differ.

**Today**
- The lamp line shows who is praying now, with **Listen in**.
- Then your next slot, today's prayer focus, announcements and the next Academy class.
- **Between watches:** the line rests and the screen leads with the next watch's date and your assignment.
- **No assignment:** a plain line saying the office hasn't assigned you yet.

**Watch**
- The current weekend, grouped by the four watches. Each slot row shows time, name and state (done, live, next, yours).
- **Your slot is a different experience:**
  - A countdown, plus a pre-flight 10 minutes before (mic check, prayer points, a quiet room reminder).
  - **Go live** opens at the start time.
  - If you're late, the slot stays open to you until its end.
  - If you don't start, the office sees "not started" and listeners see "waiting for Ndapewa".

**Live prayer, listener**
- Face, voice ring, timer, listener count and prayer points (the current one highlighted by the person praying).
- Actions: **Amen** (a light, silent reaction the person praying sees as a count), **Listening** (play/pause, which keeps playing on the lock screen) and **Ask to join**.
- **Ask to join:** the person praying can let you add your voice for a moment. This is my reading of "request-to-listen" and "participation controls". Correct me if you meant something else.
- **States:**
  - Connecting
  - Reconnecting, which keeps the timer and says "reconnecting"
  - Handover, where the hour ends, a 3-second crossfade plays and the next person's face takes over
  - Ended, with "The watch continues at 03:00"

**Live prayer, person praying**
- The same layout. The ring follows their own voice.
- Big **Mute** and **End my hour** controls; End asks to confirm.
- A join-request badge.
- Prayer points they can step through.
- **Microphone permission** is asked at pre-flight, never on first launch. If it's denied, a plain explanation and an "Open settings" link.

**Academy**
- My courses (progress shown as "Lesson 4 of 9", not a ring), the next live class, then discovery by topic.
- **Course:** lessons in order, resources (PDF, audio), and the quiz at the end.
- **Lesson:** a reading view in the ivory theme, with audio or video if attached.
- **Quiz:** one question per screen, an answer review at the end, and a pass mark set by the office.
- **Certificate:** a full-screen presentation with the member's name, course, date and the church's mark, plus share/save as PDF.

**Live classroom**
- The teacher's video is large, with a participants sheet and a raise-hand button.
- When the teacher calls on you: your mic opens, with an optional camera tile.
- Chat sits in a sheet.
- **States:** waiting for teacher, poor connection (drops to audio-only automatically), and class ended with a link to the recording if one is kept.

**Messages**
- A conversation list with unread dots and counts. Group and one-to-one chats.
- **Chat:** bubbles, attachments (photo, PDF, voice note), and a tap on a name opens the member profile.
- **States:** sending, failed (tap to retry), and empty (start a conversation with the members of your watch).

**Profile**
- Name and photo.
- Prayer stats: hours prayed, watches kept, longest run, shown as plain numbers with words.
- Learning progress and certificates.
- Settings: notifications, theme, sign out (inside settings).

## 5. Motion

- **Navigation:** native Android transitions only.
- **Press feedback:** a ripple on every touchable; a soft spring scale (0.97) on primary buttons.
- **Live signals.** The motion budget goes here:
  - The lamp dot pulses slowly (2s).
  - The voice ring follows real audio level, smoothed so it breathes rather than flickers.
  - At handover, the next person's face cross-fades in.
- **State changes:** slot rows animate in place from "next" to "live" to "done"; list inserts slide in.
- **Certificate:** one authored moment. The certificate rises and the gold seal draws in, about 900ms.
- **Haptics:** a light tap on Amen, Ask to join and Go live; a success pattern when your hour completes. Never on navigation.
- **Reduced motion:** pulses and the ring hold still and the crossfade becomes a cut. Everything still works.

## 6. Technical recommendations

- **App:** Flutter, Riverpod 3 (same as Reach) and go_router for deep links.
  - Layers: `data` (repositories), `domain` (models, rules), `ui` (screens, components).
- **Sign-in:** the same Awaken account (email and password) as the member app, on the same Supabase project. No new sign-up and no SMS cost. Members not on a watch team still get listening, Academy and Messages.
- **Schedule:** Supabase, already in use.
  - Tables: watches, slots, assignments, prayer points, courses, lessons, quizzes, results and certificates.
  - The app reads these on open and refresh. **No Supabase Realtime**, to keep load off Supabase.
- **Live prayer audio:** the church's own server, reachable from any network through the existing Cloudflare Tunnel (HTTPS/WebSocket only, because of the carrier-grade NAT).
  - The person praying sends audio over a WebSocket.
  - The server repackages it as low-latency HLS audio. Listeners play it with background playback and lock-screen controls.
  - **Latency is about 3 to 5 seconds,** fine for listening along. Cloudflare can cache the audio pieces, so the listener count barely touches the church's upload.
  - **"Ask to join" uses a direct WebSocket audio path** with under 1 second of delay.
- **Live state** (who's live, listener count, Amen, join requests, chat): a WebSocket channel on the church server.
- **Classroom:**
  - The teacher's video uses the same WebSocket ingest designed for the camera app, with low-latency HLS out to students.
  - Students speak over the direct WebSocket audio path, mixed into the class output.
  - **Honest limit:** students see the teacher about 3 to 5 seconds late, so back-and-forth feels like a radio call-in, not a video call.
  - **This is the biggest technical risk.** I'd prove it with a throwaway test before building the Academy screens.
- **Messages:** stored on the church server, delivered over the same WebSocket. Attachments use the existing upload pipeline.
- **Notifications:** "your hour starts in 10 minutes", "class is starting", new messages. They need a push service to arrive reliably on Android. This is an open question (below).
- **Desktop admin:** a new Prayer Watch module to:
  - build a weekend
  - assign slots
  - write prayer points
  - see live status ("not started" alerts)
  - author Academy courses, quizzes and certificate templates

## Open question

**Push notifications.** For alerts to arrive reliably on Android when the app is closed, the standard route is Google's Firebase Cloud Messaging. It's free, but it's a Google service the project doesn't use yet. The fully self-hosted alternative only works reliably while the app keeps a background connection open, and that drains battery and gets killed by some phone brands. My recommendation is Firebase for alerts only, with no message content passing through Google.
