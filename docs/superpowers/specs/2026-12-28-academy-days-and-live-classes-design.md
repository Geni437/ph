# Academy round 2: study days as steps, notes, and live classes

Status: approved 2026-12-28 (the user asked to build without further approval; Claude's proposals below were taken). Builds on
`2026-12-28-academy-shared-courses-design.md` (part A, built) and replaces its
"part B" sketch.

## Intent

Members of Awaken City Church study in the Prayer Watch app's Academy. A study
day should take them through everything the church prepared for that day
(devotion, scripture, a live class when there is one, resources), then
complete and return them to the course, with the next day opening only after
this one is done. Teachers run live classes from the desktop admin, and members
join from Prayer Watch. Members can take notes while studying or in a class.

The user found that part A's day screen dead-ends ("Mark as done / Mark as not
done" with no way back), resources are hard to find, and live classes don't
exist. This round fixes that.

## Rules from the user (binding)

- Only the Prayer Watch app changes on the member side. The member app stays as
  it is.
- Live classes run through our own server, our own host and the Cloudflare
  Tunnel. No third-party apps or services.
- The teacher goes live from the desktop admin; members of the class join.
- A day holds its devotion, scriptures, live class (if any) and resources.
  Completing it moves you on. You cannot open a day until the one before it is
  complete.
- No screen may leave the member stuck: every screen has a clear way out.
- Transport for the class: approach A (chosen 2026-12-28): the teacher's video
  goes out like the church live stream (low-delay HLS from our relay), and
  members who speak use the Prayer Watch live audio link.

## Goals

1. A day is a short sequence of steps with Next, a step count, Back and Close.
   The last step is **Complete day**, which saves it and returns to the course,
   with the next day now open.
2. Days lock in order. Completed days stay open for re-reading.
3. Notes: a Notes button on every step and in the classroom; my notes are
   listed on the day and the course.
4. Live classes scheduled by the office against a course day, started by the
   teacher from the desktop admin, joined by members from Prayer Watch, with
   raise-hand to speak.
5. Resources easy to find: on their day as a step, on the course page, and in an
   Academy-wide Resources list.
6. Scripture text inside the app with no outside service.

## Non-goals (this round)

- Changing the member app.
- Recording classes for replay.
- Member cameras in class (decided earlier as a later step; first audio only).
- Quizzes, certificates, Messages.
- iPhone.

## Anti-goals

- A screen with no way back.
- A day that can be completed before its steps were shown.
- Any class audio or video passing through a service we don't host.

## Approaches considered (transport)

- **A. Class video via our live-stream relay (HLS), member voices via the
  Prayer Watch audio WebSocket. Chosen.** Mostly exists; video 3 to 8 s behind,
  questions feel like a call-in show.
- B. Video and audio over our own WebSocket (~1 s). Most new work, heaviest on
  the server's upload, riskier on weak phones. Fallback if the delay test
  shows A is too slow.
- WebRTC (rejected): needs UDP, which Cloudflare Tunnel cannot carry, and a
  TURN/SFU we'd have to expose.

## Design

### Day flow (Prayer Watch)

```
Course page
  Next live class (if any) · Days · Resources · My notes
  Day 1 ✓   Day 2 (open)   Day 3 🔒 …

Day 2 (steps, in this order, only those that exist)
  1 Devotion        lesson text
  2 Scripture       one step per passage in the day's scripture reference
  3 Live class      only if a class is scheduled for this day
  4 Resources       only if the day has resources
  → Complete day    saves, returns to the course, Day 3 opens
```

- Top bar on every step: Back (previous step, or the course on step 1), the
  step count ("Step 2 of 4"), a Close (X) that returns to the course, and Notes.
- Bottom: one primary button: **Next**, and on the last step **Complete day**.
- After Complete day: back on the course with a short message "Day 2 complete.
  Day 3 is open." On the last day of a course: "Course complete" and back on the
  Academy list with the course marked done.
- Opening a completed day shows the same steps and a "Back to course" button in
  place of Complete day. "Mark as not done" is removed (Claude's call).
- A locked day shows a lock; tapping it says "Finish Day 2 first."
- Progress is the existing `bible_study_lesson_progress` row. Locking is worked
  out in the app from those rows and the day order.
- A day with no scripture reference simply has no scripture step; a day with
  nothing but the devotion is one step plus Complete day.

### Scripture text

- The World English Bible (public domain) is bundled in the app as a compact
  asset and read offline. References such as "John 3:16-18; Psalm 23" are
  split on ";" and each passage is one step. A reference the parser can't read
  shows the reference text with "Open your Bible to this passage" (no crash,
  step still counts).

### Notes

- Reuse the existing `study_notes` table (`user_id`, `lesson_id`, optional
  book/chapter/verse, `note_text`); RLS is already owner-only. Notes taken in a
  class are saved against the class's day (`lesson_id`). A note written in
  Prayer Watch also appears in the member app's existing "My notes" with no
  member-app change.
- Notes sheet: a text box that saves as you type (debounced), works offline
  (queued and sent when back online), and a list of this day's notes.
- Course page and Academy have "My notes".

### Academy tab

- **Live classes**: "Live now · Join" when a class is live; otherwise the next
  scheduled class with its time; hidden when there are none.
- **Courses**: as now, with progress.
- **Resources**: every resource from published courses, grouped by course.
- Today: "Live class now · Join" row when one is live, above "Continue
  studying".

### Live classes: data (Supabase migration 00096)

- Table `bible_study_live_classes`: id, course_id (cascade), lesson_id
  (cascade, the day it belongs to), title, starts_at, minutes, teacher_id
  (profile), status (`scheduled`, `live`, `ended`, `cancelled`), started_at,
  ended_at, created_at.
- RLS: members read classes of published courses; admins write. Starting and
  ending go through the server (it holds the stream), which updates status
  with the service role.
- Also in 00096: drop `course_resources_select_public` (deferred minor from
  part A).

### Live classes: desktop admin

- Bible Study page gets a third tab, **Live classes**: schedule a class on a
  day (title, date, time, length, teacher), edit, cancel.
- **Classroom window** (opened by Go live on a class):
  - Camera and microphone pickers (reuse the Studio's camera capture), a
    preview, and Go live / End class.
  - The stream goes to our relay exactly like the church live stream, under its
    own path (`live/class-<id>`), so members get it as HLS from our host.
  - Raised hands list: Accept (that member's mic opens) and Lower. One speaker
    at a time.
  - The speaking member's voice arrives over our WebSocket, plays in the
    teacher's headphones and is mixed into the outgoing stream, so everyone
    hears teacher and speaker together (a few seconds late for listeners).
  - Who's here: count and names.

### Live classes: server (media API)

- Class routes alongside Prayer Watch's: class state (live, HLS URL, speaker,
  hands, attendees), a member WebSocket (join, raise/lower hand, mic audio when
  accepted), and a teacher WebSocket (hands, accept/lower, the speaker's audio
  in). Sign-in checked like Prayer Watch (Supabase token).
- Start/end updates the class row (status, started_at, ended_at).
- Reuses the Prayer Watch audio framing (PCM 16 kHz frames) and pacing.

### Live classes: Prayer Watch

- Classroom screen (night theme): the teacher's video, the class title and
  "Live", Raise hand, Notes, Leave.
- When the teacher accepts: a clear "You're speaking" state with Mute and
  "Stop speaking"; microphone permission asked at this moment, not before.
- Before the class: the class card shows the time; a phone reminder 10 minutes
  before (local notification, like watch reminders).
- After the class: the step shows "This class has ended" with the member's
  notes from it.

### First task: delay test

Before the classroom is built: stream a test class path from the desktop admin
through the relay and tunnel to a phone on mobile data, and measure the delay.
Target under 8 s. If it is worse, stop and bring the numbers to the user
before choosing B.

### Errors and edge cases

- Class not live yet when Join is tapped: "The class starts at 18:00."
- Stream drops: "Reconnecting…", then "The class stream stopped" with Try
  again. The teacher's window shows the same.
- Teacher closes the admin: the server ends the class after 60 s without the
  teacher.
- Member loses network while speaking: their mic closes, the hand is lowered.
- Completing a day offline: saved on the phone and sent later; the next day
  opens on the phone at once.

## Decisions after the builder check (Claude's proposals, taken)

- A class belongs to its course and is shown on its day as an optional step.
  It never blocks completing a day: days complete from devotion, scripture and
  resources. (Replaces the "class step must have happened" idea above; the
  class step is informational: Join when live, the time when scheduled,
  "Ended" afterwards.)
- Who is in a class: anyone who has started the course (at least one day
  done) and not finished it, plus anyone opening the course page while it is
  live. They see "Live now · Join" and get the 10-minute reminder. No sign-up
  list.
- Classes publish to a separate relay app (`class/<id>`) that is never
  restreamed to social media. The HLS address is unlisted and handed only to
  signed-in members by the class state route (same privacy as Prayer Watch's
  live audio).
- The teacher signs in to the desktop admin with an admin or staff account;
  the server's teacher check is the admin check.
- A class and the church live stream don't run at the same time (home upload
  ~0.65 Mbit/s). Class video goes out at a low bitrate.
- Delay test: Claude prepares the relay change (shorter HLS segments for the
  class app) and a test; the user deploys and measures on mobile data.

## Calls made by Claude (check these)

- "Mark as not done" removed; completed days are re-readable.
- Scripture is the World English Bible, bundled offline.
- Notes reuse `study_notes`, so they also appear in the member app's My notes.
- A class belongs to one course day.
- Member cameras deferred; audio-only participation this round.
- One speaker at a time.

## Left to the builder

- Exact layouts within the Night Watch design system (`pw_tokens`).
- The Bible asset format and parser details.
- How the desktop window mixes the speaker's audio (Studio mixer engine or a
  simpler mix), as long as listeners hear both voices.
