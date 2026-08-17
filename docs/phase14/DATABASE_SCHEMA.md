# Phase 14 — Database Schema (Optimization, Security, Docs, Release)

One new migration, no new tables, no RLS changes, no new security-definer helper. **Applied to the live project** (`bgtnvenbjrnplmsajzly`, via the Management API SQL endpoint — the same workaround every migration since Phase 11 has used) and verified via a follow-up `pg_indexes`/`information_schema` cross-reference — see `TEST_REPORT.md`.

## `00028_add_performance_indexes.sql`

```sql
create index if not exists idx_announcements_created_by on public.announcements (created_by);
create index if not exists idx_bible_study_lesson_progress_user_id on public.bible_study_lesson_progress (user_id);
create index if not exists idx_bible_study_lessons_course_id on public.bible_study_lessons (course_id);
create index if not exists idx_dream_entries_user_id on public.dream_entries (user_id);
create index if not exists idx_dream_entries_tag_id on public.dream_entries (tag_id);
create index if not exists idx_dream_entries_replied_by on public.dream_entries (replied_by);
create index if not exists idx_event_rsvps_user_id on public.event_rsvps (user_id);
create index if not exists idx_events_category_id on public.events (category_id);
create index if not exists idx_gifts_user_id on public.gifts (user_id);
create index if not exists idx_gifts_fund_id on public.gifts (fund_id);
create index if not exists idx_gifts_recurring_gift_id on public.gifts (recurring_gift_id);
create index if not exists idx_growth_habit_logs_user_id on public.growth_habit_logs (user_id);
create index if not exists idx_ministries_category_id on public.ministries (category_id);
create index if not exists idx_ministries_leader_id on public.ministries (leader_id);
create index if not exists idx_ministry_members_user_id on public.ministry_members (user_id);
create index if not exists idx_ministry_members_decided_by on public.ministry_members (decided_by);
create index if not exists idx_prayer_requests_user_id on public.prayer_requests (user_id);
create index if not exists idx_prayer_requests_ministry_id on public.prayer_requests (ministry_id);
create index if not exists idx_prayer_requests_replied_by on public.prayer_requests (replied_by);
create index if not exists idx_prayer_wall_posts_user_id on public.prayer_wall_posts (user_id);
create index if not exists idx_prayer_wall_reactions_user_id on public.prayer_wall_reactions (user_id);
create index if not exists idx_recurring_gifts_user_id on public.recurring_gifts (user_id);
create index if not exists idx_recurring_gifts_fund_id on public.recurring_gifts (fund_id);
create index if not exists idx_sermon_bookmarks_sermon_id on public.sermon_bookmarks (sermon_id);
create index if not exists idx_sermon_playback_progress_sermon_id on public.sermon_playback_progress (sermon_id);
create index if not exists idx_sermons_category_id on public.sermons (category_id);
create index if not exists idx_testimonies_user_id on public.testimonies (user_id);
```
27 indexes, one per foreign-key column that had no usable index (not even as a composite unique's leftmost column) as of the end of Phase 12. `create index if not exists` rather than a bare `create index` — safe to re-run, and consistent with this migration touching many tables at once rather than one feature's own schema.

## How the gap was found

A live cross-reference of `information_schema.table_constraints`/`key_column_usage` (every foreign-key column, 34 total across 30 tables) against `pg_indexes` (every existing index's leftmost column) found 27 of those 34 uncovered. The 7 already covered were incidental — each happens to be the leftmost column of a composite `unique(...)` constraint some earlier phase declared for a different reason (e.g., `event_rsvps_event_id_user_id_key` covers `event_id` as a side effect of enforcing "one RSVP per user per event," not because anyone deliberately indexed it for read performance).

## No RLS changes

This migration touches only indexes. Every table's RLS policies are unchanged — see `KNOWN_ISSUES.md` for this phase's one real RLS *finding* (no admin visibility on `gifts`/`recurring_gifts`), which was deliberately left unfixed pending a separate decision, not folded into this migration.

## Live verification summary (see `TEST_REPORT.md` for the full detail)

Applied via the Management API, recorded into `supabase_migrations.schema_migrations`. A follow-up query confirmed all 27 target columns are now covered — parsed by pulling every index's leftmost column and every foreign-key column locally (a Postgres-side regex attempt to do the same comparison in SQL failed silently due to escaping through the Management API's JSON transport, corrected by doing the comparison in JS instead of debugging the regex further).

Separately, as part of this phase's RLS audit (not a schema change, a live query using existing tables): a real throwaway account's direct query for another real account's rows on `gifts`/`recurring_gifts` (filtering by that other account's `user_id` explicitly) returned `[]` in both cases — closing Phase 4's own `REMAINING_RISKS.md` #6, which had flagged this specific cross-account check as never having been performed with a second real session.
