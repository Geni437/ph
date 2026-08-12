# Phase 11 — Database Schema (Testimony Tracker + a Phase 8 retrofit)

Three new migrations, one new table, no new security-definer helper. **All three have been applied to the live project** (`bgtnvenbjrnplmsajzly`, via the Management API SQL endpoint — `supabase db push` failed to authenticate against the pooler in this environment, so each migration's SQL was executed directly and then recorded into `supabase_migrations.schema_migrations` to keep the CLI's own bookkeeping in sync) and verified with real, live account round-trips — see `TEST_REPORT.md`.

## `00023_fix_prayer_wall_profile_visibility.sql` — retroactive Phase 8 fix

```sql
create policy "profiles_select_by_wall_post_author" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.prayer_wall_posts p where p.user_id = profiles.id
  ));
```
Phase 8 shipped assuming any member could see any other wall poster's real name — the feature's entire premise — but no `profiles` policy was ever written for it. It only appeared to work in Phase 8's original testing because the one real account used for cross-account verification also happened to be a Phase 6 ministry leader, incidentally covered by `profiles_select_ministry_leaders`. Purely additive, `exists()`-scoped to exactly this relationship (the same shape Phase 6/7 established for their own additive `profiles` policies); anonymous posts have `user_id is null`, so an anonymous poster's identity can never be exposed through it. See `docs/phase8/BUGS_FIXED.md` and `docs/phase8/KNOWN_ISSUES.md` for the Phase 8-side writeup, and `TEST_REPORT.md` below for the live before/after proof.

## `00024_create_testimony_tracker_tables.sql`

```sql
create table public.testimonies (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles (id) on delete cascade,
  title        text,
  description  text not null check (char_length(trim(description)) between 1 and 4000),
  is_public    boolean not null default true,
  is_approved  boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create trigger trg_testimonies_set_updated_at before update on public.testimonies for each row execute function public.set_updated_at();
```
No tag/category system this phase — unlike Dream Journal, tags weren't asked for here, so none exist. `is_public` defaults to `true` — the deliberate, client-confirmed inversion of Dream Journal's `is_shared` (defaults `false`), since a testimony's whole point is usually to encourage others rather than to stay private. No anonymity concept — a testimony is inherently attributed, unlike `prayer_requests`/`prayer_wall_posts`.

## `00025_testimony_tracker_rls_policies.sql`

```sql
alter table public.testimonies enable row level security;

create policy "testimonies_self_select" on public.testimonies
  for select to authenticated using (auth.uid() = user_id);
create policy "testimonies_self_insert" on public.testimonies
  for insert to authenticated
  with check (auth.uid() = user_id and not is_approved);
create policy "testimonies_self_update" on public.testimonies
  for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id and not is_approved);
create policy "testimonies_self_delete" on public.testimonies
  for delete to authenticated using (auth.uid() = user_id);

create policy "testimonies_public_select" on public.testimonies
  for select to authenticated using (is_public and is_approved);

create policy "testimonies_admin_select_public" on public.testimonies
  for select to authenticated using (public.is_admin(auth.uid()) and is_public);
create policy "testimonies_admin_approve_public" on public.testimonies
  for update to authenticated
  using (public.is_admin(auth.uid()) and is_public)
  with check (public.is_admin(auth.uid()) and is_public);
create policy "testimonies_admin_moderate_public" on public.testimonies
  for delete to authenticated using (public.is_admin(auth.uid()) and is_public);

create policy "profiles_select_by_approved_testimony" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.testimonies t
    where t.user_id = profiles.id and t.is_public and t.is_approved
  ));
```

This is the first genuinely **three-tier** visibility model in this codebase — not two states like every prior phase's table, but: the author always sees their own row (any state); an admin additionally sees any `is_public` row regardless of `is_approved`, to moderate the pending queue, and can approve or delete/reject it; and *every* authenticated member sees a row once it is both `is_public` and `is_approved` — a genuine "whole congregation" read class Phases 6–10 never needed (their "other people can see this" cases were always admin-only or leader-only).

The `self_insert`/`self_update` `with check (... and not is_approved)` clause is the same privilege-escalation-proof-by-construction pattern Phase 7's `prayer_requests_self_insert`/`_update` used for `status = 'pending'`, reused here for a second purpose: it is *also* the entire mechanism by which editing an approved testimony forces re-review, with no trigger needed. Verified live, this has a sharp edge worth documenting precisely: **a `PATCH` that omits `is_approved` from its payload entirely is rejected outright (`42501`), not silently left unapproved.** PostgREST's partial update only touches the columns present in the payload, so the resulting row keeps its *prior* `is_approved` value; if that prior value was `true`, the `with check` fails the update rather than silently preserving the stale approval. This is a stricter, fail-closed property than "reset to false" — but it means the client must always explicitly include `is_approved: false` on every self-update, which `TestimonyTrackerRemoteDataSource.updateTestimonyRow` does unconditionally.

## Live verification summary (see `TEST_REPORT.md` for the full sequence)

Verified with three real throwaway accounts (author, a promoted admin, and an unrelated viewer), in one continuous pass: the Phase 8 retrofit (a real display name now resolves where it previously returned `null`); a new testimony always lands `is_approved: false` regardless of an admin-forged payload attempt; a pending public testimony is invisible to a random viewer but visible in the admin review queue with the real author name; a non-admin's attempt to approve someone else's testimony affects zero rows; a real admin's approval succeeds and the viewer immediately sees it; the author's own edit reverts it to pending and it disappears from the viewer's feed again; a private testimony is invisible to both the admin's review queue and a direct-id lookup; a non-owning, non-admin delete attempt affects zero rows; the author's own self-delete succeeds; and an admin's moderation-delete succeeds on a public (even still-pending) row. All throwaway accounts were deleted afterward, confirmed `remaining: 0`.

## Sample data inserted this phase

One approved public testimony and one pending public testimony, authored by the two existing real seed accounts (Macveren, Phase4 Debug) — the same "one of each visible state" pattern every prior phase's seed data has used. **This is placeholder/test content**, not the client's real testimonies — see `KNOWN_ISSUES.md`.
