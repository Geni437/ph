# Academy: shared courses, resources and live classes

Date: 2026-12-28. Approved in conversation ("yes") the same day.

## Intent

The church wants one place to teach and train people. Instead of building a
separate Academy, the existing **Bible Study** becomes the Academy:

- the office manages everything from the desktop admin's Bible Study page;
- each course gains **resources** (files and links) and, later, **live
  classes** (a teacher on video, members can raise a hand and speak);
- the **member app** (Awaken City Church) and the **Prayer Watch app** show the
  same courses, the same resources and the same progress, because both sign in
  with the same account.

## Today (what this builds on)

- Supabase tables `bible_study_courses` (title, description, cover image,
  `is_published`, sort order), `bible_study_lessons` (the "days": title,
  scripture reference, body text, sort order), `bible_study_lesson_progress`
  (per user, per day), `study_notes`.
- Live data: 5 published courses, 36 days.
- Desktop admin: Bible Study page (courses list + a days panel per course).
- Member app: course list, course days with progress and notes.
- Prayer Watch app: an Academy tab that shows "Coming soon".
- Files: cover images live in the Supabase `content-images` bucket; audio and
  video go to the church server's media pipeline (tus upload, transcoded to
  HLS, served from the public media host).

## Goals

1. Resources on a course: PDF documents, audio, video, and web links, each with
   a title, in an order the office sets. A resource belongs to the whole course
   or to one day.
2. The office adds, reorders and removes resources on the Bible Study page.
   Removing a resource removes its file (the user's rule: deleted means gone
   from the server).
3. Member app: a course shows its resources; a day shows that day's resources.
4. Prayer Watch app: the Academy tab lists the published courses; a course
   shows its days (read, mark done) and its resources, with progress shared
   with the member app. Today shows a "Continue studying" row for a course the
   member has started and not finished.
5. Later (part B): live classes, scheduled per course and joined from both apps.

## Non-goals

- Quizzes and certificates (after live classes).
- Restricting a course to certain people: every published course is open to
  all signed-in members in both apps, as Bible Study works today (Claude's
  call when the question was left open; can be added later).
- Editing day text in the phone apps.
- Downloading resources for offline use.

## Anti-goals

- Two copies of the course content. There is one catalogue; both apps read it.
- Paid services. Supabase stays within the free plan: only PDFs go to Supabase
  Storage (small); audio and video go to the church server.
- Breaking the existing Bible Study in the member app or its progress data.

## Approaches considered (part A)

1. **Extend Bible Study (chosen).** Add a resources table next to the existing
   course and day tables; both apps read them. Reuses the data, admin page and
   progress members already have.
2. A separate Academy catalogue for the Prayer Watch app. Rejected: two places
   to manage and two sets of progress; the user asked to reuse Bible Study.
3. Resources as free text links inside the day body. Rejected: no files, no
   clean delete, no order, nothing the apps can show as a list.

## Design, part A: shared courses and resources

### Data (Supabase migration 00095)

`bible_study_resources`:
- `id` uuid pk; `course_id` → courses (cascade); `lesson_id` → lessons,
  nullable (null = the whole course; cascade);
- `kind` in `pdf | audio | video | link`;
- `title` 1 to 150 characters;
- `url` text: the public URL of the PDF or the web link (must start with
  `https://`); null for audio and video, whose playback address only exists
  after the server has transcoded them. The apps look it up from `media_id`
  when the resource is opened, the way the member app already plays sermons
  (`media_server_remote_datasource.dart`). Until it is ready they show
  "Still being prepared";
- `media_id` uuid, nullable: the church server media item for audio/video
  (used to delete it);
- `storage_path` text, nullable: the object path for a PDF in the bucket;
- `sort_order` int; `created_at`.
- RLS: read follows the course (published, or admin), same as days today,
  including the existing anonymous read of public content; insert/update/delete
  admin only.

Storage bucket `course-resources`: public read; admin insert/delete;
`application/pdf` only; 20 MB per file.

### Church server

- A new media content type `study` so course audio/video stays out of the
  sermon and TV lists. The rest of the pipeline (upload, transcode, delete,
  storage sweep) is unchanged.
- Two server places change: `VALID_CONTENT_TYPES` in `routes/media.ts`, and a
  new `server/db/init` SQL file that widens `media_items_content_type_check`,
  applied to the server database during the deploy.
- Needs the server deploy (same push + pull as Prayer Watch).

### Desktop admin (Bible Study page)

- A course's panel gets two tabs: **Days** (today's panel) and **Resources**.
- Resources tab: a list (kind icon, title, which day or "Whole course"),
  drag or up/down to reorder, delete with confirm.
- **Add resource**: choose PDF, audio, video or link; title; "Whole course" or
  a day.
  - PDF: file picker, uploaded to the bucket.
  - Audio/video: the existing upload queue (one at a time, pause/resume,
    video compressed first), content type `study`.
  - Link: an https URL.
- Delete removes the row and its file (bucket object or media item).
- Deleting a whole day or course must also remove its resources' files, not
  only the rows the database cascade removes. This applies to deletes from
  the desktop page and from the older admin console screens
  (`lib/features/admin_console`).
- A day's edit form shows that day's resources read-only with a link to the
  Resources tab.

### Member app

- Course screen: a **Resources** section under the course header (course-wide
  resources).
- Day view: that day's resources under the text.
- Opening: PDF and links open in the phone's viewer/browser; audio plays in
  the app's audio player; video plays in the app's video player.
- Needs a Play release of the member app.

### Prayer Watch app

- Academy tab: published courses (cover, title, number of days, progress bar).
- Course page: description, resources, the list of days with done marks.
- Day page: scripture reference, text, that day's resources, **Mark as done**
  (writes `bible_study_lesson_progress`, same as the member app).
- Today: "Continue studying: <course>, day N" for the most recently touched
  unfinished course; hidden when there is none.
- New dependencies: `url_launcher` (PDF/links) and a video player
  (`video_player`), matching the member app. Audio uses the app's just_audio.
- Look: the Night Watch design system (ivory day theme for Academy; Newsreader
  headings, InstrumentSans body), no new colours.

### Errors and edge cases

- A resource whose file failed to upload is never saved (row written only after
  the upload completes).
- Unpublishing a course hides its resources in both apps (RLS).
- A broken link or missing file shows "This resource can't be opened right
  now" instead of crashing.
- Offline: the Academy list and course pages show the last loaded copy with the
  same offline banner as the schedule; resources need a connection.

## Design, part B: live classes (separate plan, after a delay test)

- Table `bible_study_live_classes`: course, title, starts_at, length, teacher
  (a profile), status (scheduled, live, ended).
- Admin: a **Live classes** tab per course (schedule, edit, cancel) and a
  **Start class** button for the teacher.
- Both apps: "Live classes" strip on the course and on Today; a reminder 10
  minutes before; join the class.
- Classroom: teacher video and audio; members raise a hand; when the teacher
  accepts, that member's microphone joins (same low-delay audio link as Prayer
  Watch). Members may turn their camera on while speaking (decided earlier).
- First step: a short test of video delay through the church server (Cloudflare
  Tunnel, CGNAT) to choose how the teacher's video is carried. The design of
  the classroom is settled after that test.

## Calls made by Claude (check these)

- Every published course is open to all members in both apps.
- PDFs in a Supabase bucket (20 MB cap); audio/video on the church server as
  content type `study`.
- Audio/video play from `media_id`, not a stored URL.
- PDFs and links open in the phone's own viewer/browser.

## Left to the builder

- Exact widget layout within the design systems above.
- Whether reordering is drag or up/down buttons.
- How the Prayer Watch app caches courses (same pattern as the schedule cache).
