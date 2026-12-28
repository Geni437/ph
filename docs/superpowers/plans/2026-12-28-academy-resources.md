# Academy Part A: Shared Courses and Resources Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Courses, days and resources (PDF, audio, video, link) from Bible Study, managed in the desktop admin and shown in the Prayer Watch app's Academy tab. The member app is not changed at all (user instruction 2026-12-28).

**Architecture:** One new table `bible_study_resources` plus a public `course-resources` bucket. Resource code lives in the desktop admin module only (`lib/desktop_admin/modules/bible_study/`), so `lib/features/bible_study` and every member-app file stay as they are. The admin removes a course's or day's resource files before it deletes the course or day. The Prayer Watch app reads the rows. Audio and video go through the media server with a new content type `study`, and play through the existing `resolvePlayback`.

**Tech Stack:** Supabase (Postgres, RLS, Storage), Fastify media API, Flutter 3.41.6 + Riverpod 3 + supabase_flutter, video_player, just_audio, url_launcher.

**Spec:** `docs/superpowers/specs/2026-12-28-academy-shared-courses-design.md` (Part A only)

## Global Constraints

- Do not modify the member app: no edits under `lib/features/`, `lib/main.dart` flows, or member builds.
- No costs, no paid or third-party services, no Supabase Realtime. Do not break existing Bible Study screens.
- Every supabase-dart `.order()` passes `ascending: true` unless descending is meant.
- Resource kinds: `pdf | audio | video | link`. Title 1 to 150 characters. Links must start with `https://`.
- Bucket `course-resources`: public read, admin insert/delete, PDF only (`application/pdf`), 20 MB.
- Error copy: "This resource can't be opened right now"; media not yet transcoded: "Still being prepared".
- Never print or commit `env/*.json`, keystores or `key.properties`. No push or merge without asking.
- Version bumps: PH `1.0.0+27`, Prayer Watch `1.0.0+4`, admin installer `1.0.0.27`. One named build on the Desktop each.
- Commit trailer: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. Deleting a course that has resources: the bucket PDF and the media item both go, even if one removal fails (the DB delete still happens; failures are logged, not thrown).
2. A member who is not signed in, or a draft (unpublished) course: no resources leak through RLS.
3. A video resource still transcoding: the member sees "Still being prepared", not a broken player.
4. Prayer Watch Academy offline: the last cached course list shows, not an error screen.
5. Resources added to a day show only on that day; course-wide resources (lesson_id null) show on the course page.

Each line has a test in the owning task (Tasks 1, 3, 6).

---

### Ruling carried into execution

Audio/video rows store the media server file URL in `url` and the item id in `media_id`; playback calls `resolvePlayback(url)`. This slightly differs from the spec's "url null, resolve from media_id" but reuses the tested code path and still never stores an HLS URL.

### Task 1: Migration 00095 (table, RLS, bucket)

**Files:**
- Create: `supabase/migrations/00095_bible_study_resources.sql`
- Test: `supabase/tests/academy_resources_check.sql`

**Interfaces:**
- Produces: table `public.bible_study_resources(id uuid pk default gen_random_uuid(), course_id uuid not null references bible_study_courses on delete cascade, lesson_id uuid null references bible_study_lessons on delete cascade, kind text check in ('pdf','audio','video','link'), title text check length 1..150, url text not null, media_id uuid null, storage_path text null, sort_order int not null default 0, created_at timestamptz default now())`; index on `(course_id, sort_order)`; bucket `course-resources`.

- [ ] **Step 1: Write the check SQL** (runs inside a rolled-back transaction): as a member, select of a resource on a published course returns 1 row; on an unpublished course returns 0; anon on an unpublished course returns 0; member insert raises; admin insert succeeds; deleting the course removes the resource row; a `kind='zip'` insert raises; a title of 151 chars raises. Read policies mirror the existing `bible_study_lessons` policies (copy their predicate shape).
- [ ] **Step 2: Run** `node tool/supabase_sql.mjs --rollback supabase/tests/academy_resources_check.sql` — Expected: FAIL, relation does not exist.
- [ ] **Step 3: Write the migration** (table, index, RLS select following the course's lesson policies, admin-only insert/update/delete via `public.is_admin(auth.uid())`, bucket insert with `public=true, file_size_limit=20971520, allowed_mime_types=array['application/pdf']`, storage policies like 00035 for bucket `course-resources`).
- [ ] **Step 4: Run** the check with the migration prepended in the same rolled-back run — Expected: all checks pass.
- [ ] **Step 5: Apply** `node tool/supabase_sql.mjs --migrate 00095 bible_study_resources supabase/migrations/00095_bible_study_resources.sql`, rerun the check — Expected: pass.
- [ ] **Step 6: Commit** both files.

### Task 2: Server content type `study`

**Files:**
- Modify: `server/api/src/routes/media.ts` (`VALID_CONTENT_TYPES` gains `'study'`)
- Create: `server/db/init/013_media_study_type.sql` (drop and re-add `media_items_content_type_check` with the old list plus `study`)
- Modify: `docs/prayer-watch/DEPLOY.md` (add the step: run `013_media_study_type.sql`, restart API)
- Test: existing server test that covers content types (or add a case in the media route test)

- [ ] **Step 1:** Add a test asserting a create with `contentType: 'study'` is accepted (400 before).
- [ ] **Step 2:** Run it — Expected: FAIL.
- [ ] **Step 3:** Make the two changes; `npx tsc --noEmit` clean.
- [ ] **Step 4:** Run the test — Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 3: Admin resources data (desktop admin module only)

**Files:**
- Create: `lib/desktop_admin/modules/bible_study/resources/bible_study_resource.dart`, `resources_repository.dart`, `resources_providers.dart`
- Test: `test/desktop_admin/bible_study/resources_repository_test.dart`

**Interfaces:**
- Produces:
  - `enum ResourceKind { pdf, audio, video, link }`; `class BibleStudyResource { id, courseId, lessonId?, kind, title, url, mediaId?, storagePath?, sortOrder; fromRow(Map); }`
  - `ResourcesRepository(SupabaseClient, {Future<void> Function(String mediaId)? deleteMedia})`: `list(courseId)` (order `sort_order` ascending), `create({...})`, `reorder(List<String> idsInOrder)`, `delete(BibleStudyResource)`, `uploadPdf(courseId, fileName, bytes) -> (path, publicUrl)`, `removeFilesForCourse(courseId)`, `removeFilesForLesson(lessonId)`. File-removal failures are caught and logged, never thrown.
  - `resourcesRepositoryProvider`, `courseResourcesProvider(courseId)`.
  - The desktop screen's `_deleteCourse`/`_deleteLesson` call `removeFilesFor…` before the existing delete view model.

- [ ] **Step 1:** Tests (MockClient, as in `prayer_watch_queries_test.dart`): list request uses `sort_order.asc`; `fromRow` parses all kinds and rejects unknown; `delete` removes the storage object for pdf and calls deleteMedia for video; `removeFilesForCourse` with a pdf + video row removes both; a storage failure does not throw (Review Focus 1).
- [ ] **Step 2:** Run — Expected: FAIL (missing types).
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run — Expected: PASS.
- [ ] **Step 5:** Commit.

### Task 4: Desktop admin Resources tab

**Files:**
- Modify: `lib/desktop_admin/modules/bible_study/bible_study_desktop_screen.dart` (Days | Resources tabs in the right panel)
- Create: `lib/desktop_admin/modules/bible_study/resources_panel.dart`
- Test: `test/desktop_admin/bible_study/resources_panel_test.dart`

**Interfaces:**
- Consumes: Task 3 `ResourcesRepository` + `courseResourcesProvider`; `mediaServerRemoteDataSourceProvider.uploadMedia(contentType: 'study')`.
- UI: list of resources (kind icon, title, "Day N" or "Whole course"), Add menu: PDF (file picker, ≤20 MB, uploads to bucket), Audio/Video (upload with progress), Link (title + https URL validation). Up/down reorder. Delete with `showAdminConfirmDialog`.

- [ ] **Step 1:** Widget tests with the fake repo: shows rows in order; link form rejects `http://` with an inline error; delete asks to confirm then calls `deleteResource`; empty state "No resources yet" with an Add button.
- [ ] **Step 2:** Run — Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run — Expected: PASS; `flutter analyze` clean for touched files.
- [ ] **Step 5:** Commit.

### Task 6: Prayer Watch Academy

**Files (repo `AwakenPrayerWatch`):**
- Create: `lib/data/academy_repository.dart`, `lib/domain/academy_models.dart`, `lib/ui/academy/academy_screen.dart`, `course_screen.dart`, `day_screen.dart`, `resource_opener.dart`
- Modify: `lib/ui/shell.dart` (Academy tab body), Today screen ("Continue studying" row), `pubspec.yaml` (url_launcher, video_player)
- Test: `test/data/academy_repository_test.dart`, `test/ui/academy_test.dart`

**Interfaces:**
- `AcademyRepository(SupabaseClient, cache)`: `courses()` (published, `sort_order` ascending), `lessons(courseId)`, `resources(courseId)`, `completedLessonIds()`, `setDone(lessonId, bool)` (upsert `onConflict: 'lesson_id,user_id'` / delete). Caches the last course list and lesson list in shared preferences; on network failure returns the cache (Review Focus 4).
- Playback: media item id from `/files/<uuid>.<ext>`, GET `https://media-api.kingdomplatformchurch.site/api/media/:id`, HLS when `transcode_status=='ready'`, else "Still being prepared".

- [ ] **Step 1:** Tests: request uses `sort_order.asc` (MockClient, as in `watch_repository_test.dart`); offline returns cached list; Academy lists courses with "3 of 7 done"; day page Mark as done calls `setDone`; Today shows "Continue studying" for the first course with an unfinished day and hides it when none.
- [ ] **Step 2:** Run — Expected: FAIL.
- [ ] **Step 3:** Implement in the app's day theme (pw_theme tokens, no new colors).
- [ ] **Step 4:** `flutter test` and `flutter analyze` — Expected: all pass, clean.
- [ ] **Step 5:** Commit in the PW repo.

### Task 7: Release builds

- [ ] PW: bump to `1.0.0+4`, `flutter build apk --release`, install on the S24 (R5CX12F0PYR), copy to `Desktop\Awaken Prayer Watch 1.0.0 (4).apk`, delete the (3) APK.
- [ ] PH: bump to `1.0.0+27` (admin installer only; no member build); Windows admin installer `1.0.0.27` per the installer memory recipe (PowerShell, capital `C:`, clear ephemeral and stamps first, not alongside an Android build); remove older installers from the Desktop.
- [ ] Full PH suite: same 19 pre-existing failures only. Commit version bumps.

## Final checks

- Run: PH `flutter test` → Expected: no new failures beyond the known 19.
- Run: PW `flutter test` → Expected: all pass.
- Run: `server/api` `npx tsc --noEmit` → Expected: clean.
