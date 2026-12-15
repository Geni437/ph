# Testimonies Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Staff post testimonies (picture, title, story) and publish them from the desktop admin. Members read them on Home, in a Testimonies feed and on a detail page, and react with a heart or a thumbs-up, with visible counts.

**Architecture:**
- One migration reshapes the empty `testimonies` table into staff-authored posts.
- It adds `testimony_reactions`, with one reaction per member per testimony.
- A `security definer` counts function returns hearts, thumbs and the member's own reaction, so members never read other members' rows.
- A new `lib/features/testimonies` feature follows the same layers as Events and Prayer.

**Tech Stack:** Flutter, Riverpod (riverpod_annotation), go_router, freezed, supabase_flutter, mocktail; Postgres RLS tested live with rolled-back SQL.

**Spec:** `docs/superpowers/specs/2026-12-15-community-features-design.md` (Testimonies sections, Two interfaces).

## Global Constraints

- Migration `supabase/migrations/00082_testimonies_v2.sql` (spec said 00081; numbers moved up by one).
- Reaction kinds are `heart` | `thumbs_up`. Each member has one reaction per testimony:
  - tapping the other kind switches it;
  - tapping the same kind removes it.
- Published testimonies are readable signed out. Reactions need sign-in; signed-out taps push `AppRoutes.login`.
- Members never see who reacted, only counts.
- Title is 1–200 characters and the story 1–4000 (the existing check). Both are trimmed.
- Images go in the `content-images` bucket, folder `testimonies/`. The user said to keep this as planned.
- Members app: phone-first, existing look. Reactions use the Lucide heart and thumbs-up icons, filled with colour when chosen, rather than emoji glyphs. They render the same on every phone and match the app's icon set.
- Admin: Community → Testimonies, after Events.
- No member submissions and no comments (spec non-goals). Empty states say what's coming. No invented sample testimonies.

## Review Focus

1. **Double tap on a reaction** → one change, no duplicate-key error. (Task 2 `reacting twice is harmless`; Task 3 `reactions ignore taps while saving`.)
2. **Reaction fails to save** → the count and highlight roll back, and a toast explains. (Task 3 `a failed reaction rolls back`.)
3. **Signed-out reaction** → goes to sign-in. (Task 3.)
4. **No published testimonies** → Home hides the section; the feed says "Testimonies from the church will appear here." (Task 3.)
5. **Picture missing or broken** → the community art fallback, no broken-image box. (Task 3 `a testimony without a picture still looks finished`.)

---

### Task 1: Database

**Files:** `supabase/migrations/00082_testimonies_v2.sql`, `supabase/tests/testimonies_test.sql`

**Produces:**
- `testimonies` changes:
  - `user_id` becomes nullable, with the FK `on delete set null` (the staff author).
  - `title` becomes not null, with a check of 1–200 characters after trimming.
  - New column `image_url text`.
  - `is_approved` is renamed to `is_published`.
  - `is_public` is dropped.
  - Index `(is_published, created_at desc)`.
- `testimonies` policies:
  - Drop every old policy.
  - Add `testimonies_select_published` (`to anon, authenticated using (is_published)`).
  - Add `testimonies_admin_all`.
- `testimony_reactions` table: `(testimony_id → testimonies on delete cascade, user_id → profiles on delete cascade, kind text check in ('heart','thumbs_up'), created_at, primary key (testimony_id, user_id))`.
- `testimony_reactions` policies:
  - Owner insert and update: `user_id = auth.uid()` and the testimony is published.
  - Owner delete.
  - Owner select (own rows only).
  - Admin select.
- `public.testimony_reaction_counts(p_ids uuid[]) returns table(testimony_id uuid, hearts int, thumbs int, my_reaction text)`:
  - Definer function covering published testimonies only.
  - `my_reaction` is null when signed out.
  - Granted to anon and authenticated.

- [ ] **Step 1: write the failing test.** The test reuses the users and helpers from `events_test.sql`, and P creates a published testimony T1 and a draft T2. Checks:
  - `signed out sees only published testimonies`
  - `members cannot post testimonies`
  - A hearts T1, then:
    - `no reaction on a draft`
    - `cannot react for someone else`
    - `one reaction per member` (a second insert raises 23505)
  - A switches to `thumbs_up` via update.
  - B hearts T1, then `counts hearts and thumbs` (1 and 1) and `my reaction is mine` (B sees heart).
  - `members see only their own reactions`
  - `no counts for drafts`
  - A deletes, then the count drops.
  - `admin sees every reaction`
- [ ] **Step 2: run it.** Expected: FAIL.
- [ ] **Step 3: write the migration, then dry-run** it with the test inside `--rollback`. Expected: `all testimony checks passed`.
- [ ] **Step 4: apply the migration and re-run the test.**
  - `--migrate 00082 testimonies_v2`
  - Expected: passes.
- [ ] **Step 5: commit:** `Testimonies: staff posts and member reactions`.

### Task 2: Data layer

**Files:**
- `lib/features/testimonies/domain/entities/testimony.dart`: freezed `Testimony`, `enum ReactionKind { heart, thumbsUp }`, `TestimonyDraft`.
- `lib/features/testimonies/domain/repositories/testimonies_repository.dart`
- `lib/features/testimonies/data/datasources/testimonies_remote_datasource.dart`
- `lib/features/testimonies/data/repositories/testimonies_repository_impl.dart`
- `lib/features/testimonies/presentation/providers/testimonies_providers.dart`
- Tests: `test/features/testimonies/data/testimonies_repository_impl_test.dart` and `test/features/testimonies/fakes/fake_testimonies_repository.dart`

**Produces:**
- `Testimony { id, title, story, String? imageUrl, bool isPublished, DateTime createdAt, int hearts, int thumbs, ReactionKind? myReaction }`
  - `Testimony withReaction(ReactionKind? next)` returns the counts adjusted for switching or removing.
- `TestimoniesRepository`:
  - `published({int limit = 30})` returns newest first, with counts.
  - `testimony(id)`.
  - `react(id, userId, ReactionKind? kind)`: null deletes the row; otherwise it upserts on `(testimony_id, user_id)`.
  - Admin methods:
    - `all()` returns drafts too, with counts.
    - `save(TestimonyDraft)`. A blank title gives `'Give the testimony a title.'`; a blank story gives `'Write the testimony first.'`; over 4000 characters gives `'Keep the story under 4000 characters.'`.
    - `delete(id)`.
    - `setPublished(id, bool)`.
- Providers:
  - `publishedTestimoniesProvider`
  - `testimonyDetailProvider(id)`
  - `adminTestimoniesProvider`
- The fake repository records these calls:
  - `'react:<id>:<kind|none>'`
  - `'save:<title>:pub=<b>'`
  - `'publish:<id>:<b>'`
  - `'delete:<id>'`

- [ ] **Step 1: write the failing tests.**
  - `null datasource → NetworkFailure`
  - `a row maps counts and my reaction`
  - `reacting sends the kind`
  - `taking a reaction back deletes it`
  - `reacting twice is harmless`
  - `switching moves one count across`, as a pure test of `withReaction`
  - `a blank title is refused`
  - `a blank story is refused`
- [ ] **Step 2: run them.** Expected: compile failure.
- [ ] **Step 3: implement.** Run build_runner, then revert unrelated generated files.
- [ ] **Step 4: run the tests again.** Expected: they pass.
- [ ] **Step 5: commit:** `Testimonies: data layer`.

### Task 3: Members app

**Files:**
- `lib/features/testimonies/presentation/screens/testimonies_screen.dart`: a vertical feed with pull to refresh.
- `lib/features/testimonies/presentation/screens/testimony_detail_screen.dart`
- `lib/features/testimonies/presentation/widgets/testimony_card.dart`: the feed card (16:9 cover, title, two-line excerpt, counts) and a compact `TestimonyHomeCard` (232 wide, in the `_ServiceCard` shape).
- `lib/features/testimonies/presentation/widgets/reaction_bar.dart`: two pill toggles, a heart and a thumbs-up, each with its count. Tooltips: "Love this" and "This encouraged me".
- Routes: `testimonies = '/testimonies'` and `testimonyDetail(id)`.
- Home: a section titled "Testimonies" after "Grow this week", only when there is at least one published testimony.
  - It shows a horizontal row of the latest 5.
  - A "See all" text button sits on the section title row.

**Copy:**
- Screen title: "Testimonies".
- Empty feed: "Testimonies from the church will appear here."
- Toast on failure: the failure message.

- [ ] **Step 1: write the failing tests.**
  - `the feed shows title, excerpt and counts`
  - `a testimony opens in full`
  - `tapping heart adds one and highlights it`, recorded as `react:t1:heart`
  - `tapping heart again takes it back`, recorded as `react:t1:none`
  - `switching from heart to thumbs moves the count`
  - `reactions ignore taps while saving`
  - `a failed reaction rolls back`
  - `signed out, reacting goes to sign-in`
  - `a testimony without a picture still looks finished`: no overflow at 360 wide.
  - `the feed explains when there are none`
  - `home shows the latest testimonies and See all opens the feed`
  - `home hides testimonies when there are none`
  - Screenshots at 360 and 412 wide go to `%TEMP%/testimony_shots`.
- [ ] **Step 2: run them.** Expected: they fail.
- [ ] **Step 3: implement.** The detail screen holds an optimistic local `Testimony` with a `_saving` guard, and rolls back on failure.
- [ ] **Step 4: run the tests and look at the screenshots.**
- [ ] **Step 5: commit:** `Testimonies: members read and react`.

### Task 4: Desktop admin — Community → Testimonies

**Files:**
- `lib/desktop_admin/modules/testimonies/testimonies_desktop_screen.dart`:
  - The list has filter chips "Published" (default), "Drafts" and "All". Each row shows a thumbnail, the title, a status chip, the heart and thumbs counts, and the date.
  - The detail BoardCard shows the picture, title, story and counts, with Edit, Publish or Unpublish, and Delete (confirm).
- `testimony_admin_form.dart`: title, picture (folder `testimonies`), story (8 lines) and a Published switch, opened with `showAdminFormDialog(width: 560)`.
- Nav: Community → Testimonies, using `Icons.auto_awesome_outlined`, after Events. Route `/testimonies`.

- [ ] **Step 1: write the failing tests.**
  - `published, drafts and all filter the list`
  - `a new testimony is saved from the form`
  - `a refused save keeps the form open`
  - `publishing and unpublishing`
  - `deleting asks first`
  - `the detail shows the reaction counts`
  - `the sidebar lists Testimonies after Events`
  - Screenshots.
- [ ] **Step 2: run the tests.** Expected: they fail.
- [ ] **Step 3: implement.**
- [ ] **Step 4: run the tests again and check the screenshots.** Expected: they pass.
- [ ] **Step 5: commit:** `Admin: Community → Testimonies page`.

### Task 5: Verification

- [ ] `flutter analyze`. Run `flutter test test/features test/desktop_admin test/core` and expect only the known pre-existing failures. Run the SQL tests for prayer, events and testimonies.
- [ ] One final whole-branch review covers Events and Testimonies together. Then run the members app on the phone so the user can see it, and release only after the user has seen it.
