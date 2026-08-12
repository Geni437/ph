# Phase 8 — Database Schema (Prayer Wall)

Two new tables, no new security-definer helper (reuses Phase 1's `is_admin(uid)` as-is), and — unlike Phases 6 and 7 — **no additive policy on `profiles`**, since a wall post's poster name is public to every authenticated member already; there's no leader/admin-only relationship to thread through. No other phase's schema changes.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) and verified with real post/react/moderate round-trips, including live cross-account reaction and admin-vs-non-admin delete checks — see `TEST_REPORT.md`.

## `prayer_wall_posts`

```sql
create table public.prayer_wall_posts (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid references public.profiles (id) on delete set null,
  is_anonymous  boolean not null default false,
  message       text not null check (char_length(trim(message)) between 1 and 2000),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint prayer_wall_posts_anonymity_consistent check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id is not null)
  )
);

create trigger trg_prayer_wall_posts_set_updated_at before update on public.prayer_wall_posts for each row execute function public.set_updated_at();
```
Same anonymity-consistency constraint as Phase 7's `prayer_requests`, for the same reason: it holds even for a write that bypasses RLS entirely (the `admin_all` policy included), so there is no code path that can ever leave an anonymous post traceable to a user. Verified live: a legitimate anonymous insert's `user_id` was confirmed `null` via a direct database query, not just hidden by the client.

## `prayer_wall_reactions`

```sql
create table public.prayer_wall_reactions (
  id          uuid primary key default gen_random_uuid(),
  post_id     uuid not null references public.prayer_wall_posts (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (post_id, user_id)
);
```
One row per `(post, user)`. There is deliberately no update path and no self-delete — a reaction, once made, is permanent this phase (see `ARCHITECTURE_SUMMARY.md`/`KNOWN_ISSUES.md`). The `unique` constraint is the hard backstop against double-reacting: verified live, a real account's second reaction attempt on the same post it had already reacted to was rejected with a `23505` duplicate-key error, not silently ignored or duplicated.

## RLS — `prayer_wall_posts`

```sql
alter table public.prayer_wall_posts enable row level security;

create policy "prayer_wall_posts_select_authenticated" on public.prayer_wall_posts
  for select to authenticated using (true);

create policy "prayer_wall_posts_self_insert" on public.prayer_wall_posts
  for insert to authenticated
  with check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id = auth.uid())
  );

create policy "prayer_wall_posts_admin_all" on public.prayer_wall_posts
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```
No self-update or self-delete policy exists — confirmed live that a post's own author cannot delete it (a `DELETE` as the creator affected zero rows), only an admin can (verified with a real account promoted to `admin` via direct SQL, whose delete succeeded and removed the row).

## RLS — `prayer_wall_reactions`

```sql
alter table public.prayer_wall_reactions enable row level security;

create policy "prayer_wall_reactions_select_authenticated" on public.prayer_wall_reactions
  for select to authenticated using (true);

create policy "prayer_wall_reactions_self_insert" on public.prayer_wall_reactions
  for insert to authenticated with check (auth.uid() = user_id);

create policy "prayer_wall_reactions_admin_all" on public.prayer_wall_reactions
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```
Public read is required so every client can compute a post's praying count and check whether the signed-in user has already reacted — the same reasoning `prayer_wall_posts_select_authenticated` uses. `self_insert`'s check was verified live in both directions: an account inserting its own reaction succeeded, and the same account attempting to insert a reaction row under a *different* account's `user_id` (impersonation) was rejected by RLS.

## Sample data inserted this phase

Three `prayer_wall_posts` rows (two named, one anonymous) and two `prayer_wall_reactions` rows (cross-reactions between the two seeded real accounts). During live verification, a real device session (signed in as the seeded "Macveren" account) also created two organic posts through the actual app UI ("jop", "trst") and reacted to one of them — these were left in place as additional, genuinely-produced sample content rather than deleted, since a public wall's nature already tolerates arbitrary short member posts. **All of this is placeholder content**, not the client's real prayer wall, per every prior phase's sample-content caveat — see `KNOWN_ISSUES.md`.
