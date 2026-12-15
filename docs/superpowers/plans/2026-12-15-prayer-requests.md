# Prayer Requests Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Members ask for prayer (named or anonymous, privately or on a community wall), track Pending/Answered with the pastors' reply, and pray for one another with "I prayed"; staff manage it all from a new Community → Prayer page in the desktop admin.

**Architecture:** One Supabase migration reshapes the empty `prayer_requests` table, adds `prayer_request_prayers`, and exposes the wall through a `security definer` function so members never read `profiles`. A new `lib/features/prayer` feature (datasource → repository returning `Result` → Riverpod providers) serves both the members screens and the admin page.

**Tech Stack:** Flutter, Riverpod (riverpod_annotation), go_router, freezed, supabase_flutter, mocktail; Postgres/RLS on the live Supabase project, tested with rolled-back SQL through the Management API.

**Spec:** `docs/superpowers/specs/2026-12-15-community-features-design.md` (the Prayer sections, the Anonymity decision, and the "Two interfaces, never mixed" rule).

## Global Constraints

- Anonymous hides the name from **other members only**; admins always see the asker. Form copy, verbatim: "Hidden from other members; only the pastors see your name".
- Status values: `pending` | `answered`; member-facing labels "Pending" / "Answered".
- Message length 1–2000 characters (trimmed).
- Members never read `profiles` through this feature; names reach members only from `prayer_wall()`.
- Members app: phone-first, existing look (Home cards, `Premium*` widgets, bottom sheets like the Prophetic Seed prayer sheet, Fraunces headings); no tables, stat-tile grids or side panels. Tap targets ≥ 48 dp.
- Desktop admin: existing DESIGN.md look; new sidebar section **Community** after Content, first item **Prayer**.
- Signed-out members: actions push `AppRoutes.login` (as Giving does); nothing crashes or shows a raw error.
- No push notifications.
- Supabase migrations: `supabase/migrations/00079_prayer_requests_v2.sql`, applied with its `supabase_migrations.schema_migrations` row through the Management API using the session's `$env:SUPABASE_ACCESS_TOKEN` (the Windows user copy is the wrong account; never revoke either).
- Colours from the theme; light by default.

## Review Focus

1. A signed-out member taps "Ask for prayer" or "I prayed" → goes to sign-in, no error toast. (Task 3 test `signed out, asking for prayer goes to sign-in`.)
2. A 2000-character request on a wall card and in My requests → no overflow; the card shows 6 lines with "Read more". (Task 3 test `a very long request fits its card`.)
3. Fast double tap on "I prayed" → one state change, no duplicate-key error shown. (Task 2 test `praying twice is harmless`; Task 3 test `I prayed ignores taps while saving`.)
4. Member withdraws a request the pastor answered a moment ago → friendly "This request was already answered, so it stays." and the list refreshes. (Task 1 SQL check `cannot withdraw an answered request`; Task 3 test `withdrawing an answered request explains why`.)
5. A member reading another member's private request, or any `profiles` row via prayer tables → nothing returned. (Task 1 SQL checks `member B cannot see A's private request`, `no profile leak`.)

---

### Task 1: Database — reshape prayer tables, wall function, RLS (with SQL tests)

**Files:**
- Create: `supabase/migrations/00079_prayer_requests_v2.sql`
- Create: `supabase/tests/prayer_requests_test.sql`
- Create: `tool/supabase_sql.mjs` (runs a .sql file through the Management API; `--rollback` wraps it in `begin; … rollback;`; `--migrate <version> <name>` wraps it in `begin; … insert into supabase_migrations.schema_migrations(version,name) …; commit;`; exits 1 and prints the error message on failure)

**Interfaces:**
- Produces (SQL):
  - `prayer_requests(id, user_id, is_anonymous, share_on_wall, wall_hidden, message, status 'pending'|'answered', admin_reply, replied_at, replied_by, answered_at, created_at, updated_at)`
  - `prayer_request_prayers(request_id, user_id, created_at, unique(request_id,user_id))`
  - `public.prayer_wall(p_limit int default 30, p_before timestamptz default null) returns table(id uuid, message text, status text, created_at timestamptz, display_name text, prayed_count int, i_prayed boolean, is_mine boolean)` — `security definer`, `stable`, `set search_path = public`; rows where `share_on_wall and not wall_hidden`, newest first, `created_at < p_before` when given; `display_name` null when `is_anonymous`; raises if `auth.uid()` is null.
  - `public.prayer_request_counts(p_ids uuid[]) returns table(request_id uuid, prayed_count int)` — `security definer`; for the owner's My requests and the admin list.

- [ ] **Step 1: Write `tool/supabase_sql.mjs`** — reads `SUPABASE_ACCESS_TOKEN` and `SUPABASE_PROJECT_REF` (default `thauugdxgbolwjzhlkkt`) from env; POSTs `{query}` to `https://api.supabase.com/v1/projects/<ref>/database/query`; prints rows or the error `message`.

- [ ] **Step 2: Write the failing SQL test `supabase/tests/prayer_requests_test.sql`**

Setup inside the (rolled-back) transaction: insert three `auth.users` rows (A member, B member, P admin; set P's `profiles.role` to admin the way `is_admin` reads it). A helper `as_user(uuid)` does `set local role authenticated; select set_config('request.jwt.claims', json_build_object('sub', $1, 'role','authenticated')::text, true);` and `reset role` returns to the owner. Each check is a `do $$ … assert …, '<label>'; $$` block:

```sql
-- as A
insert … (user_id A, message 'Pray for my mother', is_anonymous true,  share_on_wall true)   -- ok
insert … (user_id A, message 'Private one',       is_anonymous false, share_on_wall false)  -- ok
assert (insert with user_id = B fails)                         , 'cannot ask as someone else';
assert (insert with message '   ' fails)                       , 'blank message refused';
assert (update set status='answered' affects 0 rows)           , 'member cannot answer';
-- as B
assert (select count(*) from prayer_requests) = 0              , 'member B cannot see A''s private request';
assert (select display_name from prayer_wall() where message='Pray for my mother') is null, 'anonymous hides the name on the wall';
assert not exists(select 1 from prayer_wall() where message='Private one'), 'private requests stay off the wall';
insert into prayer_request_prayers (request_id=<wall id>, user_id B)                       -- ok
assert (select prayed_count from prayer_wall() where …) = 1 and i_prayed  , 'I prayed counts once';
assert (second identical insert raises unique_violation)       , 'one prayer per member';
assert (select count(*) from profiles where id = A) = 0        , 'no profile leak';
-- as P (admin)
assert (select count(*) from prayer_requests) = 2              , 'pastors see every request';
assert (select user_id from prayer_requests where message='Pray for my mother') = A, 'pastors see who asked anonymously';
update … set status='answered', admin_reply='We prayed', answered_at=now() where message='Pray for my mother';
update … set wall_hidden = true where message='Pray for my mother';
-- as A
assert (select admin_reply from prayer_requests where …) = 'We prayed', 'member reads the reply';
assert (delete answered row affects 0 rows)                    , 'cannot withdraw an answered request';
assert (delete pending 'Private one' affects 1 row)            , 'can withdraw a pending request';
assert not exists(select 1 from prayer_wall() where message='Pray for my mother'), 'hidden posts leave the wall';
-- signed out
assert (prayer_wall() as anon raises)                          , 'the wall needs sign-in';
```

- [ ] **Step 3: Run it to verify it fails**

Run: `node tool/supabase_sql.mjs --rollback supabase/tests/prayer_requests_test.sql`
Expected: FAIL — `column "share_on_wall" … does not exist` (or the first assert).

- [ ] **Step 4: Write `00079_prayer_requests_v2.sql`**

Drop constraint `prayer_requests_anonymity_consistent`; `delete from prayer_requests` is NOT needed (table empty) — instead map statuses: `update … set status='pending' where status in ('received','praying')`, then replace the status check with `('pending','answered')` and default `'pending'`; add `share_on_wall`, `wall_hidden` (bool default false), `answered_at`. Replace policies: drop `prayer_requests_self_insert`, `prayer_requests_leader_select`, `profiles_select_by_prayer_request_leader`; create `prayer_requests_owner_insert` (`user_id = auth.uid()`), keep `prayer_requests_self_select`, `prayer_requests_owner_delete_pending` (`user_id = auth.uid() and status = 'pending'`), keep `prayer_requests_admin_all`. Create `prayer_request_prayers` + RLS (`owner insert/delete user_id = auth.uid()`, `admin select`). Drop `prayer_wall_reactions`, `prayer_wall_posts` (empty) and `profiles_select_by_wall_post_author`. Create both functions; `grant execute … to authenticated`, `revoke … from anon, public`. Index `prayer_requests(share_on_wall, wall_hidden, created_at desc)`.

- [ ] **Step 5: Apply the migration and re-run the test**

Run: `node tool/supabase_sql.mjs --migrate 00079 prayer_requests_v2 supabase/migrations/00079_prayer_requests_v2.sql` then `node tool/supabase_sql.mjs --rollback supabase/tests/prayer_requests_test.sql`
Expected: migration ok; test prints `all prayer checks passed` (last statement `select 'all prayer checks passed'`).

- [ ] **Step 6: Commit**

```bash
git add tool/supabase_sql.mjs supabase/migrations/00079_prayer_requests_v2.sql supabase/tests/prayer_requests_test.sql
git commit -m "Prayer: requests with an owner, a community wall and I prayed"
```

### Task 2: Data layer — entities, datasource, repository, providers

**Files:**
- Create: `lib/features/prayer/domain/entities/prayer_request.dart` (freezed `PrayerRequest`, enum `PrayerStatus { pending, answered }` with `label`)
- Create: `lib/features/prayer/domain/entities/prayer_wall_post.dart` (freezed)
- Create: `lib/features/prayer/domain/entities/admin_prayer_request.dart` (freezed)
- Create: `lib/features/prayer/domain/repositories/prayer_repository.dart`
- Create: `lib/features/prayer/data/datasources/prayer_remote_datasource.dart`
- Create: `lib/features/prayer/data/repositories/prayer_repository_impl.dart` (+ `prayerRepositoryProvider`, null datasource when Supabase isn't configured, like `GivingRepositoryImpl`)
- Create: `lib/features/prayer/presentation/providers/prayer_providers.dart`
- Test: `test/features/prayer/data/prayer_repository_impl_test.dart`
- Create: `test/features/prayer/fakes/fake_prayer_repository.dart`

**Interfaces:**
- Consumes: Task 1 tables and functions.
- Produces:
  - `PrayerRequest { String id; String message; bool isAnonymous; bool shareOnWall; bool wallHidden; PrayerStatus status; String? adminReply; DateTime? repliedAt; DateTime createdAt; int prayedCount }`
  - `PrayerWallPost { String id; String message; PrayerStatus status; DateTime createdAt; String? displayName; int prayedCount; bool iPrayed; bool isMine }`
  - `AdminPrayerRequest { PrayerRequest request; String? askerName; String? askerPhone }`
  - `abstract class PrayerRepository`:
    - `Future<Result<void>> ask({required String userId, required String message, required bool isAnonymous, required bool shareOnWall})`
    - `Future<Result<List<PrayerRequest>>> myRequests(String userId)`
    - `Future<Result<void>> withdraw(String id)` — 0 rows deleted → `Failure.validation('This request was already answered, so it stays.')`
    - `Future<Result<List<PrayerWallPost>>> wall({int limit = 30, DateTime? before})`
    - `Future<Result<void>> setPrayed(String requestId, String userId, {required bool prayed})` — a unique-violation on insert counts as success
    - `Future<Result<List<AdminPrayerRequest>>> allRequests()`
    - `Future<Result<void>> reply(String id, String reply, String adminId)` (sets `admin_reply`, `replied_at`, `replied_by`)
    - `Future<Result<void>> setStatus(String id, PrayerStatus status)` (answered sets `answered_at = now`, pending clears it)
    - `Future<Result<void>> setWallHidden(String id, {required bool hidden})`
  - Providers: `myPrayerRequestsProvider` (FutureProvider, empty when signed out), `prayerWallProvider` (AsyncNotifier with `loadMore()` and `togglePrayed(PrayerWallPost)` — optimistic, rolled back on failure, ignores a toggle while one for the same post is in flight), `adminPrayerRequestsProvider`.
  - `FakePrayerRepository` records calls as strings (`'ask:<msg>:anon=<b>:wall=<b>'`, `'prayed:<id>:<b>'`, `'withdraw:<id>'`, `'reply:<id>:<text>'`, `'status:<id>:<status>'`, `'hidden:<id>:<b>'`) and returns configurable lists/failures.

- [ ] **Step 1: Write the failing tests** (mocktail `MockPrayerRemoteDataSource`, rows as the datasource returns them)

```dart
test('null datasource → every call is a NetworkFailure', …);            // ask, myRequests, wall, allRequests
test('a wall row maps name, counts and my prayer', () async {
  when(() => ds.wallRows(limit: 30, before: null)).thenAnswer((_) async => [
    {'id': 'r1', 'message': 'Pray for my mother', 'status': 'pending', 'created_at': '2026-12-15T10:00:00Z',
     'display_name': null, 'prayed_count': 3, 'i_prayed': true, 'is_mine': false}]);
  final post = (await repo.wall()).dataOrNull!.single;
  expect((post.displayName, post.prayedCount, post.iPrayed, post.status), (null, 3, true, PrayerStatus.pending));
});
test('my requests carry their prayed count', …);                         // rows + counts rpc → prayedCount 2
test('withdrawing an answered request explains why', …);                 // ds.deleteRequest returns 0 → failure message above
test('praying twice is harmless', …);                                    // ds throws PostgrestException(code: '23505') → success
test('an admin row reads the asker even when anonymous', …);             // askerName 'Jane Doe', request.isAnonymous true
test('answering stamps answered_at; reopening clears it', …);            // verify ds.updateRequest payloads
```

- [ ] **Step 2: Run to verify they fail** — `flutter test test/features/prayer/data` → compile errors (types missing).

- [ ] **Step 3: Implement entities, datasource (raw rows; `from('prayer_requests')`, `rpc('prayer_wall')`, `rpc('prayer_request_counts')`, admin select `'*, asker:profiles!prayer_requests_user_id_fkey(display_name, phone)'`), repository, providers; run build_runner** (`dart run build_runner build --delete-conflicting-outputs`, then revert any unrelated regenerated `.g.dart` files).

- [ ] **Step 4: Run tests** — `flutter test test/features/prayer/data` → all pass.

- [ ] **Step 5: Commit** — `git commit -m "Prayer: data layer"`.

### Task 3: Members app — Prayer screen, ask sheet, Home card, Profile row

**Files:**
- Create: `lib/features/prayer/presentation/screens/prayer_screen.dart` (`PrayerScreen({PrayerTab initialTab = PrayerTab.wall})`, enum `PrayerTab { wall, mine }`)
- Create: `lib/features/prayer/presentation/widgets/ask_for_prayer_sheet.dart` (`Future<bool> showAskForPrayerSheet(BuildContext)`)
- Create: `lib/features/prayer/presentation/widgets/prayer_wall_card.dart`, `my_prayer_request_card.dart`
- Modify: `lib/core/routing/app_routes.dart` (`static const String prayer = '/prayer'; static const String myPrayerRequests = '/prayer?tab=mine';`), `lib/core/routing/app_router.dart` (route, full-screen over the shell like `propheticSeed`)
- Modify: `lib/features/church_hub/presentation/screens/home_dashboard_screen.dart` — a full-width `_PrayerCard` directly under `_GrowRow` (BackgroundCard `CardBackground.community`, `BrandIcon.prayerRequests`, title "Prayer", subtitle "Ask for prayer · pray for others") → `context.push(AppRoutes.prayer)`
- Modify: `lib/features/profile/presentation/screens/profile_screen.dart` — `_ProfileRow` "My prayer requests" → `AppRoutes.myPrayerRequests`
- Test: `test/features/prayer/presentation/prayer_screen_test.dart`, `test/features/church_hub/presentation/home_prayer_card_test.dart`

**Interfaces:**
- Consumes: Task 2 providers, `FakePrayerRepository`, `currentUserIdProvider`.

**Copy (verbatim):** screen title "Prayer"; segments "Prayer wall" / "My requests"; button "Ask for prayer"; sheet title "How can we pray for you?"; field hint "Share what's on your heart"; name choice "Show my name" / "Anonymous" with helper "Hidden from other members; only the pastors see your name"; sharing choice "Pastors only" / "Also share on the prayer wall"; send "Send request"; success "We're praying with you" + "You'll find it under My requests."; wall button "I prayed" (count beside it; pressed state "You prayed"); badges "Pending" / "Answered"; reply heading "From the pastors"; own-post tag "You"; empty wall "No one has shared a request yet. Be the first to ask for prayer."; empty mine "You haven't asked for prayer yet."; signed-out mine "Sign in to ask for prayer and follow your requests."; "Withdraw" with confirm sheet "Withdraw this request?".

- [ ] **Step 1: Write the failing widget tests** (ProviderScope overrides: `prayerRepositoryProvider` → fake, `currentUserIdProvider` → `'u1'` or `null`; phone size 412×915)

```dart
testWidgets('the wall shows names, hides anonymous ones, and counts prayers', …);   // 'Jane' card + 'Anonymous' card, '3'
testWidgets('I prayed marks the post and adds one', …);                            // tap → 'You prayed', '4', fake.calls has 'prayed:r1:true'
testWidgets('I prayed ignores taps while saving', …);                               // fake delays; two taps → one call
testWidgets('asking anonymously for the wall sends both choices', …);               // calls contains 'ask:Healing for my son:anon=true:wall=true'; success copy shown
testWidgets('the send button waits for a message', …);                              // empty/whitespace → disabled
testWidgets('my requests show status and the pastors reply', …);                    // 'Answered', 'From the pastors', 'We prayed with you'
testWidgets('withdrawing an answered request explains why', …);                     // fake.withdraw → failure → toast text from Task 2
testWidgets('signed out, asking for prayer goes to sign-in', …);                    // GoRouter with /login stub; tap 'Ask for prayer' → login route shown
testWidgets('a very long request fits its card', …);                                // 2000-char message; no overflow; 'Read more' visible
testWidgets('opens on My requests from the profile link', …);                       // PrayerScreen(initialTab: mine) shows 'My requests' selected
testWidgets('home shows the Prayer card and opens Prayer', …);                      // home_prayer_card_test
```

Each test also asserts `tester.takeException()` is null. A final `screenshot` test writes `prayer_wall.png`, `prayer_mine.png`, `prayer_ask.png` at 360×780 and 412×915 to `%TEMP%/prayer_shots` (load fonts like the guide screenshot test).

- [ ] **Step 2: Run to verify they fail** — `flutter test test/features/prayer/presentation` → compile errors.

- [ ] **Step 3: Implement** the screen (`PremiumScaffold` + `PremiumAppBar`, `PremiumSegmentedControl`, pull-to-refresh, wall pagination when scrolled within 400 px of the end, sticky bottom `PremiumButton` "Ask for prayer"), the sheet (layout and styling of `prayer_request_sheet.dart`, but theme colours, `PremiumSegmentedControl` for each choice, 2000-character counter), the cards (`PremiumCard`; long text clamps to 6 lines with "Read more" expanding in place), the Home card, the Profile row, and the route.

- [ ] **Step 4: Run tests, then look at the screenshots** — `flutter test test/features/prayer test/features/church_hub` → all pass; open each PNG and fix anything cramped, clipped or off-brand against the Home screen; re-run.

- [ ] **Step 5: Commit** — `git commit -m "Prayer: members can ask, track and pray for one another"`.

### Task 4: Desktop admin — Community → Prayer page

**Files:**
- Create: `lib/desktop_admin/modules/prayer/prayer_desktop_screen.dart`
- Modify: `lib/desktop_admin/shell/desktop_nav_items.dart` (new item `section: 'Community'`, label 'Prayer', icon `Icons.volunteer_activism_outlined`, after Taxonomy), `lib/core/routing/admin_routes.dart` (`prayer = '/prayer'`), `lib/desktop_admin/routing/desktop_admin_router.dart`
- Test: `test/desktop_admin/prayer/prayer_desktop_screen_test.dart`

**Interfaces:**
- Consumes: `adminPrayerRequestsProvider`, `PrayerRepository` admin methods, `currentUserIdProvider`, `showAdminDesktopToast`, `AdminDataTable` / `AdminStatusChip` as Users and Giving use them.

Layout: page title "Prayer requests"; filter chips "Pending" (default) · "Answered" · "All" · "On the wall" with counts; list (asker name, "Anonymous to members" chip when anonymous, "On the wall" chip, message first line, date, prayed count, status chip); selecting a row opens a right-hand detail panel: full message, asker name and phone (email isn't on profiles), reply field + "Save reply", "Mark answered" / "Move back to pending", and when on the wall "Hide from the wall" / "Show on the wall".

- [ ] **Step 1: Write the failing widget tests** (1600×1000, fake repository with one anonymous wall request from Jane Doe and one answered private request)

```dart
testWidgets('pending requests show first, with who asked even when anonymous', …);  // 'Jane Doe', 'Anonymous to members'
testWidgets('filters switch between pending, answered, all and the wall', …);
testWidgets('a reply is saved and the request marked answered', …);                 // calls: 'reply:r1:We prayed with you', 'status:r1:answered'
testWidgets('a wall post can be hidden', …);                                        // 'hidden:r1:true'
testWidgets('the sidebar lists Prayer under Community', …);                         // desktop_nav_items: section 'Community', label 'Prayer'
```

Plus a `screenshot` test writing `admin_prayer.png` at 1600×1000 and 1280×720.

- [ ] **Step 2: Run to verify they fail.**
- [ ] **Step 3: Implement** the page, nav item and route.
- [ ] **Step 4: Run tests and check the screenshots** against the Users/Giving pages.
- [ ] **Step 5: Commit** — `git commit -m "Admin: Community → Prayer page"`.

### Task 5: Full verification and release

- [ ] **Step 1:** `flutter analyze` (no new errors/warnings in touched files); `flutter test test/features test/desktop_admin test/core` — compare failures with the known pre-existing list (auth, profile, router, admin forms, premium_image_picker, connectivity_banner); no new ones.
- [ ] **Step 2:** Re-run `node tool/supabase_sql.mjs --rollback supabase/tests/prayer_requests_test.sql` → `all prayer checks passed`.
- [ ] **Step 3:** Bump `pubspec.yaml` build number; build the members app bundle and the admin installer per the `one_release_build_only` and `windows_admin_installer` memories; Desktop gets the new admin installer, the old one is removed; open the bundle's folder.
- [ ] **Step 4:** Commit and push.
