# Admin Dashboard — Architecture Summary

## Scope

The client asked for a "full build of admin dashboard," then clarified via direct questions that it should be its own installable app (not a section bolted onto the member app), should "manage all the data" (every admin-write-ready catalog table with no in-app authoring UI — SQL-only since Phase 4), and should add admin visibility into Giving, which had zero admin-read access since Phase 4. Structure, access-control, and non-admin-handling were each confirmed via clarifying questions rather than assumed:
- **Structure**: same Flutter project, a second build flavor/entry point ("Awaken Admin"), not a separate codebase — maximizes reuse of the existing Supabase client, theming, error handling, and (critically) every admin review/moderation screen already built across Phases 6–11.
- **Access control**: the role check happens inside `AdminHomeScreen` itself, after auth resolves and before any admin content renders — not a router-level redirect. A non-admin who successfully authenticates is shown "Admin access only" and signed out; there's no member dashboard to fall back to in this app.
- **Giving**: a narrow, additive, SELECT-only RLS policy pair (`gifts_admin_select`/`recurring_gifts_admin_select`) plus a read-only overview screen — writes stay server-role-only, unchanged since Phase 4.

## One reusable generic catalog editor, not eight bespoke ones

A live schema check across all seven admin-write-ready catalog tables (plus sermon categories, eight total) found they fall into exactly three shapes: name+sort_order, name/title+description+sort_order, and "+one extra field" (`funds`' `is_active` boolean; `bible_study_lessons`' `course_id` foreign key, optional `scripture_reference`, and a long-text `body`). Rather than eight bespoke screens, this is one config-driven pair — `AdminCatalogListScreen`/`AdminCatalogFormScreen` — each parameterized by a `CatalogTableSpec` (table name, labels, an ordered list of `CatalogFieldSpec`s covering `text`/`optionalText`/`longText`/`boolean`/`sortOrder`/`foreignKey`). One `AdminCatalogRemoteDataSource`/`AdminCatalogRepository` backs all eight tables, parameterized by a runtime table-name string (Supabase's `.from()` already accepts one) — rows are handled as `Map<String, dynamic>` rather than eight new Freezed entities, a deliberate, justified deviation from this codebase's usual "always Freezed entities" convention, since the whole point of this system is genericity across tables with genuinely different shapes.

**Foreign keys are compile-time direct references, not runtime string lookups.** `CatalogFieldSpec.referencedSpec` points directly at another `CatalogTableSpec` const object (`bibleStudyLessonsSpec`'s `course_id` field references `bibleStudyCoursesSpec` directly), rather than a `foreignKeyTable: String` resolved at runtime against the production registry. This was a mid-build refactor (see `BUGS_FIXED.md`) — the original string-lookup design broke when tested against fixture specs deliberately absent from the production registry, and the fix (a direct object reference) simultaneously improved type-safety and made the generic form trivially testable in isolation.

## New Flutter app: a second flavor, not a second project

- **Entry point & flavor** (Android only, per Phase 14's own platform-scope decision): `lib/main_admin.dart` mirrors `lib/main.dart` but runs `AwakenAdminApp`; `android/app/build.gradle.kts` adds a `productFlavors` block (`member`, `admin`), the admin flavor carrying `applicationIdSuffix = ".admin"` so both install side-by-side with distinct package IDs. Same launcher icon for both — differentiated by name ("Awaken City Church" vs. "Awaken Admin") since no second logo variant exists.
- **Reused wholesale, zero new code**: `PrayerRequestsReviewScreen`, `DreamReviewScreen`, `TestimonyReviewScreen`, `PrayerWallScreen`, and the Ministries screen trio — every one of these Phase 6–11 admin/moderation screens is wired directly into the admin router's route tree with no modification.
- **Its own deep-link handler.** The plan originally called for reusing the member app's `DeepLinkHandler` for password-reset links ("admins use forgot password too"), but that handler navigates `appRouterProvider` — a `GoRouter` instance that isn't the one mounted in the admin app's widget tree. This was caught during code review (see `BUGS_FIXED.md`) and fixed with a dedicated `AdminDeepLinkHandler` that navigates `adminRouterProvider` instead.

## Giving: read-only, additive, no new capability beyond visibility

`GivingRepository` (not a new feature) gained `getAllGifts()`/`getAllRecurringGifts()` — the same "one repository serves both member and admin views" shape `TestimonyTrackerRepository` established in Phase 11. New `AdminGift`/`AdminRecurringGift` entities join `profiles(display_name)` the same way `AdminDreamEntry`/`AdminPrayerRequest` already do, falling back to `'Member'` when the join is null. `AdminGivingOverviewScreen` lists all gifts and all recurring gifts, read-only, no actions — every write to `gifts`/`recurring_gifts` still happens exclusively server-side via Stripe, unchanged.

## Database change: migration `00029`

```sql
create policy "gifts_admin_select" on public.gifts
  for select to authenticated using (public.is_admin(auth.uid()));
create policy "recurring_gifts_admin_select" on public.recurring_gifts
  for select to authenticated using (public.is_admin(auth.uid()));
```
Purely additive, SELECT-only, closing the exact gap Phase 14's own security audit flagged (`docs/phase14/KNOWN_ISSUES.md` #1) and Phase 4's own `KNOWN_ISSUES.md` #6 ("no admin UI for managing funds") in one build. See `DATABASE_SCHEMA.md` for the full detail and `REMAINING_RISKS.md` for a caveat Phase 14 explicitly warned about that this migration did not fully address.

## Code review found and fixed two real bugs before this shipped

1. The `AdminDeepLinkHandler` router-mismatch above.
2. The generic form's foreign-key dropdown gave no feedback when the referenced table had zero rows (e.g., creating a Bible Study lesson before any course exists) — it silently rendered an empty, unhelpful dropdown. Fixed with an explicit "No {table} yet — create one first" message, with a regression test.

Full detail in `BUGS_FIXED.md`.
