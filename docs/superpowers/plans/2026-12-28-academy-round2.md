# Academy round 2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Study days become steps that end in Complete day and return to the course; notes; live classes taught from the desktop admin and joined from Prayer Watch.

**Architecture:** Prayer Watch (PW, `C:\Users\Mac\Desktop\AwakenPrayerWatch`) gets a step flow, a bundled World English Bible, notes on `study_notes`, an Academy with Live classes / Courses / Resources, and a classroom screen. Supabase 00096 adds `bible_study_live_classes`. The media API gets class routes and two WebSockets (member, teacher) reusing PW audio framing; the relay skips social restreams for `class-*` streams and gives them short HLS segments. The desktop admin gets a Live classes tab and a Classroom window whose GStreamer pipeline sends camera + mic + the speaking member's voice to `live/class-<id>`.

**Tech Stack:** Flutter 3.41 / Riverpod 3 / supabase_flutter; Fastify + ws + FFmpeg (server/api); node-media-server relay; GStreamer (desktop).

**Spec:** `docs/superpowers/specs/2026-12-28-academy-days-and-live-classes-design.md`

## Global Constraints

- Member app (`lib/main.dart`, `lib/features/**`) does not change.
- No third-party services: Bible text bundled; class media only through our relay and API.
- Every screen has a way out (Back / Close); no dead ends.
- supabase `.order()` always `ascending: true` when ascending is meant.
- Copy without em-dashes.
- Versions: PW `1.0.0+5`, PH `1.0.0+28` / installer `1.0.0.28`.
- Stream key for a class: `class-<first 12 hex of the class id>` (matches `^[a-z0-9_-]{1,32}$`).

## Review Focus

1. A day whose scripture reference can't be parsed must still show a step and complete.
2. Completing a day offline must keep the next day open and send later.
3. A teacher socket dropping must end the class after 60 s, not instantly, and a reconnect inside 60 s keeps it.
4. Only one speaker at a time; a speaker disconnecting lowers their hand and frees the slot.
5. Non-admins can never open the teacher socket or write class rows.

---

### Task 1: PW day steps, Bible, locking, offline completion
**Files:** PW `lib/domain/day_steps.dart`, `lib/domain/scripture_ref.dart`, `lib/data/bible.dart`, `assets/bible/web.txt.gz`, `lib/ui/academy/day_screen.dart` (rewrite), `course_screen.dart`, `academy_models.dart` (`isOpen`, `courseDone`), `providers.dart` (pending progress queue), tests `test/domain/day_steps_test.dart`, `test/domain/scripture_ref_test.dart`, `test/ui/academy_test.dart`.
- `parseReferences(String) -> List<PassageRef>`; `PassageRef{book, chapter, verseFrom?, chapterTo?, verseTo?, label}`; unknown book → `PassageRef.unknown(label)`.
- `buildSteps(lesson, resources, liveClass?) -> List<DayStep>` order Devotion, Scripture×n, Live class, Resources.
- `AcademySnapshot.isOpen(lessonId)`: first day, or previous day done.
- Complete day: `setDone(id, true)` keeps the change when offline (queue key `pw.academy.pending.v1`, flushed on next load); pops to course with SnackBar "Day N complete. Day N+1 is open." or "Course complete" and pops to Academy.
- Tests: parser cases from live data ("1 John 4:16-18", "Psalm 27:1-3", "Genesis 2:24"), unknown book, step order, locked day tap shows "Finish Day N first.", Complete day returns to course.

### Task 2: PW notes
**Files:** PW `lib/data/notes_repository.dart`, `lib/ui/academy/notes_sheet.dart`, `my_notes_screen.dart`, provider, tests.
- `study_notes` insert/update/select by `lesson_id`; debounced autosave 800 ms; offline queue `pw.notes.pending.v1`.
- Notes button on every step and in the classroom; "My notes" on course and Academy.

### Task 3: Supabase 00096
**Files:** `supabase/migrations/00096_bible_study_live_classes.sql`, `supabase/tests/live_classes_check.sql`. Apply live.

### Task 4: Server class routes, sockets, relay
**Files:** `server/api/src/pw/classes.ts`, `routes/pw.ts` (state route), `index.ts`, `server/media-relay/src/index.ts`, `server/api/scripts/class-live-test.mjs`, `docs/prayer-watch/DEPLOY.md`.
- `GET /api/pw/class/:id/live` → `{live, hlsUrl, speakerId, hands:[{userId,name}], attendees}`.
- WS `/api/pw/class/<id>?role=teacher|member`. Teacher must be admin. Member msgs `raise`,`lower`, binary PCM only while speaker. Teacher msgs `accept {userId}`, `lowerHand {userId}`, `end`. Server → teacher: binary PCM of speaker, `state` JSON. Server → member: `state`, `speaking true/false`.
- Teacher gone 60 s → end (status ended). Start sets status live.
- Relay: `class-*` not restreamed; HLS `hls_time=1`, `hls_list_size=6` for them.

### Task 5: Desktop admin Live classes tab + Classroom
**Files:** `lib/desktop_admin/modules/bible_study/live_classes/*`, `bible_study_desktop_screen.dart` (third tab), `lib/features/live_production` untouched (copy pattern), tests.

### Task 6: PW live classes UI
**Files:** PW `lib/data/class_repository.dart`, `class_socket.dart`, `lib/ui/academy/classroom_screen.dart`, Academy sections (Live classes, Resources), Today row, reminders, tests.

### Task 7: Review, builds, deploy
- Opus review, fixes; PW APK 1.0.0+5; installer 1.0.0.28; send deploy steps to the server session.
