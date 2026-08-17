# Admin Dashboard — Test Report

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as every prior phase.

## Automated tests

```
flutter test
...
All tests passed!
```
**402/402 passing** — up from 367 before this build, zero regressions. New coverage: `admin_catalog_repository_impl_test.dart` (null-datasource branch, mocked-exception mapping, table-agnostic row-passthrough, create/update/delete forwarding), `catalog_rows_provider_test.dart`/`catalog_form_view_model_test.dart`/`catalog_delete_view_model_test.dart` (each exercised against two representative specs — a plain name+sortOrder shape and a shape covering every field type including `foreignKey` — per the plan's explicit "two specs, not eight" strategy, since the system is config-driven), `admin_catalog_form_test.dart`, `admin_catalog_list_screen_test.dart`, `admin_home_screen_test.dart` (access-denied view, admin hub, sign-out), and 4 new tests extending `giving_repository_impl_test.dart` for the admin gift/recurring-gift mappers.

Two test failures surfaced mid-build and were fixed (see `BUGS_FIXED.md` for the full diagnosis):
1. `DropdownButtonFormField` doesn't expose `items` as a public field — the test's `.items` assertion was retargeted to the underlying `DropdownButton` widget instead.
2. `admin_home_screen_test.dart`'s "shows the admin hub" test needed `scrollUntilVisible` + a trailing `pumpAndSettle` to reach the "Giving" section past a long `ListView` — the same recipe established since Phase 10.

## Database verification

1. **Migration `00029` applied for real** via the Management API SQL endpoint, recorded into `supabase_migrations.schema_migrations`.
2. **RLS verified with two real accounts** — a throwaway account promoted to `admin` via direct SQL could read all `gifts`/`recurring_gifts` rows; a throwaway `member` account could read only its own (zero rows, since it had none). Both accounts deleted afterward, confirmed `remaining: 0`.
3. **Schema/RLS for the FK-bearing table (`bible_study_lessons`) independently confirmed correct** via direct REST query outside the app (see "On-device manual verification" below for why this mattered) — `bible_study_lessons_admin_all`/`bible_study_lessons_select_authenticated` policies exist, the table has its expected 8 columns including `sort_order` and `course_id`, and a direct `GET /rest/v1/bible_study_lessons?select=*&order=sort_order` with a real admin JWT returned in 1.3 seconds with correct data.

## On-device manual verification

Both flavors built (`flutter build apk --flavor member -t lib/main.dart --debug --dart-define-from-file=env/dev.json` and the `admin` equivalent) and installed side-by-side on the connected device (`R3CN708V3RR`) with distinct package IDs (`com.kingdomplatform.kingdom_platform` / `...admin`) confirmed via `pm list packages` — no conflict.

Confirmed working, live, on-device, with real accounts:
- **Access gate**: a real non-admin account signing into the admin app sees the "Admin access only" screen with a working "Sign Out" button; a real account promoted to `admin` passes through to the hub.
- **Hub**: renders all three sections — Review Queues (5 tiles), Manage Content (one tile per catalog table, all 8 present), Giving.
- **Catalog tables with real data**: Dream Tags, Funds (including its `is_active` boolean shape), and Ministry Categories each loaded and rendered correctly.
- **Reused screens**: the Ministries screen and the Prayer Requests review screen (including replying to a real request) both worked correctly inside the admin flavor with no code changes of their own.

**Not independently confirmed on-device**: the Bible Study Lessons catalog screen (the one FK-bearing table) hung on its loading spinner during this session's device testing. Root-caused to the test device's Wi-Fi signal at the time (`dumpsys connectivity` showed RSSI -74 on a weak access point, and a direct ping to the Supabase host showed 100% packet loss), not a code defect — the identical query, run via direct `curl` from outside the device in the same window, returned correctly in 1.3 seconds (see "Database verification" above). The FK dropdown's rendering logic itself is covered by `admin_catalog_form_test.dart`'s widget tests (a populated case and the newly-added empty-referenced-table case), so this gap is specifically "not re-confirmed on this device in this session," not "unverified." Worth a quick re-check next time the device has a stronger connection — see `REMAINING_RISKS.md`.

Also confirmed as a side effect of navigating the hub: the Giving Overview tile is present and reachable; its content specifically (real gift rows rendering) was not screenshotted this session due to the same connectivity issue arising before it could be reached.
