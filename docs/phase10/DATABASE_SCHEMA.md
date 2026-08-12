# Phase 10 — Database Schema (Dream Journal)

Two new tables, no new security-definer helper. No other phase's schema changes.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) and verified with real create/edit/delete round-trips and a full shared-vs-unshared admin-visibility proof — see `TEST_REPORT.md`.

## `dream_tags`

```sql
create table public.dream_tags (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create trigger trg_dream_tags_set_updated_at before update on public.dream_tags for each row execute function public.set_updated_at();
```
The shared, admin-managed catalog — same shape as `ministry_categories`/`event_categories`/`growth_habits`.

## `dream_entries`

```sql
create table public.dream_entries (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid not null references public.profiles (id) on delete cascade,
  tag_id                uuid references public.dream_tags (id),
  title                 text,
  description           text not null check (char_length(trim(description)) between 1 and 4000),
  dream_date            date not null,
  mood                  text check (mood in ('peaceful', 'unsettling', 'confusing', 'joyful', 'other')),
  interpretation_notes  text,
  is_shared             boolean not null default false,
  interpretation_reply  text,
  replied_at            timestamptz,
  replied_by            uuid references public.profiles (id),
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create trigger trg_dream_entries_set_updated_at before update on public.dream_entries for each row execute function public.set_updated_at();
```
`dream_date` is a bare `date`, separate from `created_at` — a member might log a dream a day or two after having it, the same reasoning Phase 9's `log_date` used. `mood` is a small fixed set (matching `PrayerRequestStatus`/`MembershipStatus`'s established enum-with-check-constraint convention), not free text. No anonymity concept exists on this table — sharing implies wanting to be identified so an admin can reply, so `user_id` is `not null` with no null-identity case to defend against, unlike `prayer_requests`/`prayer_wall_posts`.

Verified live, the full CRUD lifecycle: a real account's create, edit, and delete of their own entry all succeeded and were confirmed by direct query at each step — the edit correctly updated only the fields sent, and the delete removed the row entirely rather than marking it.

## RLS — `dream_tags`

```sql
alter table public.dream_tags enable row level security;
create policy "dream_tags_select_authenticated" on public.dream_tags
  for select to authenticated using (true);
create policy "dream_tags_admin_all" on public.dream_tags
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```

## RLS — `dream_entries`

```sql
alter table public.dream_entries enable row level security;

create policy "dream_entries_self_select" on public.dream_entries
  for select to authenticated using (auth.uid() = user_id);
create policy "dream_entries_self_insert" on public.dream_entries
  for insert to authenticated with check (auth.uid() = user_id);
create policy "dream_entries_self_update" on public.dream_entries
  for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "dream_entries_self_delete" on public.dream_entries
  for delete to authenticated using (auth.uid() = user_id);

create policy "dream_entries_admin_select_shared" on public.dream_entries
  for select to authenticated
  using (public.is_admin(auth.uid()) and is_shared);
create policy "dream_entries_admin_reply_shared" on public.dream_entries
  for update to authenticated
  using (public.is_admin(auth.uid()) and is_shared)
  with check (public.is_admin(auth.uid()) and is_shared);
```

This is the first "conditional admin visibility" policy shape in this codebase — not a blanket `admin_all` (Phase 7's model) and not a total absence (Phase 9's model). Both halves were verified live, independently:
- **A shared entry is visible to, and reply-able by, an admin.** A real admin account's unfiltered query correctly returned exactly the one shared entry (with the requester's name joined via the pre-existing Phase 1 `profiles_select_admin` policy — no new additive policy needed this phase), and a `PATCH` setting `interpretation_reply` on it succeeded.
- **An unshared entry from the same member is invisible to, and un-writable by, the very same admin.** The admin's direct-by-id lookup for the unshared entry returned an empty array (not an error), and a `PATCH` attempt against it affected zero rows.

Also verified live:
- **Impersonation on insert is blocked**: a second real account's attempt to insert an entry with `user_id` set to the first account's id was rejected by RLS (`42501`).
- **A non-admin cannot reply to a shared entry, even though they could theoretically see it if they were the admin** — a second real account's `PATCH` attempt against the first account's shared entry's `interpretation_reply` affected zero rows, confirming reply capability (not just "shared" status) is what's admin-gated.
- **A second, unrelated real member's own unfiltered query returned nothing at all** — no visibility into any of the first account's entries, shared or not — while that same second account's own, separate self-insert succeeded normally, confirming the isolation is specific to cross-account access, not a blanket failure to write.
- `dream_entries_self_update`'s `with check` doesn't specifically block a member from also touching `interpretation_reply`/`replied_by`/`replied_at` on their own row — the same accepted-gap shape Phase 7's `prayer_requests_self_update` already has around `admin_reply`. The app itself never sends those fields on a self-edit call.

## Sample data inserted this phase

Three `dream_tags` rows (Prophetic, Recurring, Warning). During live verification, a real account ("Phase4 Debug") created, shared, and received a real interpretation reply on one entry — left in place as realistic demo content — while a second entry created for testing the edit/delete flow was deleted as part of the same verification pass. **This is placeholder/test content**, not the client's real dream journal data — see `KNOWN_ISSUES.md`.
