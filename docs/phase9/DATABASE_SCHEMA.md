# Phase 9 — Database Schema (Spiritual Growth Tracker)

Two new tables, no new security-definer helper. No other phase's schema changes.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) and verified with real check-in/uncheck round-trips, including a live three-way privacy proof (self-visible, invisible to another member, invisible even to an admin) — see `TEST_REPORT.md`.

## `growth_habits`

```sql
create table public.growth_habits (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 100),
  description text,
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create trigger trg_growth_habits_set_updated_at before update on public.growth_habits for each row execute function public.set_updated_at();
```
The shared, admin-managed catalog — same shape as `ministry_categories`/`event_categories`.

## `growth_habit_logs`

```sql
create table public.growth_habit_logs (
  id          uuid primary key default gen_random_uuid(),
  habit_id    uuid not null references public.growth_habits (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  log_date    date not null,
  created_at  timestamptz not null default now(),
  unique (habit_id, user_id, log_date)
);
```
One row per `(habit, member, calendar day)` — `log_date` is a bare `date`, not a `timestamptz`, because a streak is inherently day-granular; this makes "did they check in today" and "how many consecutive days" both simple equality/arithmetic rather than needing to normalize a timestamp's time-of-day on every read. The `unique` constraint is the hard backstop against double-checking the same habit twice in one day: verified live, a real account's second check-in attempt for a habit it had already checked off today was rejected with a `23505` duplicate-key error, the same defense-in-depth reasoning Phase 8's `prayer_wall_reactions` established.

Unchecking a habit **deletes the row** rather than flagging it — verified live: after an on-device uncheck, a direct database query confirmed the row was gone entirely, not status-marked.

## RLS — `growth_habits`

```sql
alter table public.growth_habits enable row level security;
create policy "growth_habits_select_authenticated" on public.growth_habits
  for select to authenticated using (true);
create policy "growth_habits_admin_all" on public.growth_habits
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```
Same authenticated-read/admin-write shape as every prior category table.

## RLS — `growth_habit_logs`

```sql
alter table public.growth_habit_logs enable row level security;
create policy "growth_habit_logs_owner_all" on public.growth_habit_logs
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
```
**No `admin_all` policy exists on this table — the first table in this codebase without one.** This was a deliberate choice per the client's explicit "no leader or admin visibility" answer, not an oversight, and it was verified live three ways:
- A real account's own logs were fully visible to itself (all three seeded/backdated rows returned correctly).
- A second real account with no relationship to the first got an empty result querying the table with no filter at all — the first account's rows are structurally invisible, not just filtered out of a UI.
- **A real account promoted to `admin` via direct SQL, querying the first account's logs by an explicit `user_id` filter, also got an empty array.** This is the specific proof that matters: it's not enough that no admin policy was *written* — this confirms that with `admin_all` genuinely absent, `is_admin()` returning `true` for the caller grants no access whatsoever to this table. Every other personal-data table in this codebase (`prayer_requests`, `prayer_wall_posts`) would have returned real rows to the same query, by design; this table is the deliberate exception.

Insert-side impersonation was also verified blocked: a second real account's attempt to insert a log row under the first account's `user_id` was rejected by RLS (`42501`).

## Sample data inserted this phase

Three `growth_habits` rows (Bible Reading, Prayer, Serving Others). During live verification, a real account ("Phase4 Debug") built a genuine 3-day streak on Bible Reading via a mix of a real check-in and two backdated rows, then unchecked and re-checked today's entry to prove the toggle round-trip; a second real account ("Macveren", the primary on-device account) also checked in — and later unchecked two of the three — through the actual app UI, leaving one active check-in in place. **All of this is placeholder/test content**, not the client's real habit-tracking data — see `KNOWN_ISSUES.md`.
