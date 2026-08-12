# Phase 7 — Database Schema (Prayer Requests)

One new table, no new security-definer helper (reuses Phase 1's `is_admin(uid)` and Phase 6's `is_ministry_leader(ministry_id, uid)` as-is), plus one new additive `select`-only policy on `profiles`. No other phase's schema changes.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) and verified with real submit/review/decide round-trips, including live insert-side and read/write RLS-isolation checks against real accounts — see `TEST_REPORT.md`.

## `prayer_requests`

```sql
create table public.prayer_requests (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid references public.profiles (id) on delete set null,
  ministry_id   uuid references public.ministries (id) on delete set null,
  is_anonymous  boolean not null default false,
  message       text not null check (char_length(trim(message)) between 1 and 2000),
  status        text not null default 'received' check (status in ('received', 'praying', 'answered')),
  admin_reply   text,
  replied_at    timestamptz,
  replied_by    uuid references public.profiles (id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint prayer_requests_anonymity_consistent check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id is not null)
  )
);

create trigger trg_prayer_requests_set_updated_at before update on public.prayer_requests for each row execute function public.set_updated_at();
```
`prayer_requests_anonymity_consistent` is the third and final layer of the anonymity guarantee (see `ARCHITECTURE_SUMMARY.md`) — it holds even for a write that bypasses RLS entirely, so there is no code path that can ever leave an anonymous row with a non-null `user_id`, or vice versa. `user_id`/`ministry_id` both `on delete set null` rather than `cascade` — a prayer request outlives the account or ministry that created/tagged it (the same reasoning Ministries used for `leader_id`, not the `on delete cascade` Events used for `event_rsvps`, since a request isn't "owned" by its ministry tag the way an RSVP is owned by its event).

## RLS

```sql
alter table public.prayer_requests enable row level security;

create policy "prayer_requests_self_insert" on public.prayer_requests for insert to authenticated
  with check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id = auth.uid())
  );

create policy "prayer_requests_self_select" on public.prayer_requests for select to authenticated
  using (auth.uid() = user_id);

create policy "prayer_requests_leader_select" on public.prayer_requests for select to authenticated
  using (ministry_id is not null and public.is_ministry_leader(ministry_id, auth.uid()));

create policy "prayer_requests_admin_all" on public.prayer_requests for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy "profiles_select_by_prayer_request_leader" on public.profiles for select to authenticated
  using (exists (
    select 1 from public.prayer_requests pr
    join public.ministries m on m.id = pr.ministry_id
    where pr.user_id = profiles.id and m.leader_id = auth.uid()
  ));
```

Verified live, all four cases:
- **Self-insert, impersonation blocked**: a real account's attempt to insert a non-anonymous row with `user_id` set to a *different* real user's id was rejected outright (`42501`, RLS violation) — never reached the table.
- **Self-insert, inconsistent-anonymity blocked**: an insert with `is_anonymous: true` but `user_id` set to the caller's own id was also rejected — the check clause requires a null `user_id` whenever `is_anonymous` is true, no exceptions.
- **Self-insert, legit anonymous succeeds**: `is_anonymous: true, user_id: null` succeeded, and the resulting row's `user_id` was confirmed null via a direct database query — not just hidden by the client.
- **Leader read, no write**: a ministry's leader could `select` a request tagged to their ministry (with the requester's name correctly joined via `profiles_select_by_prayer_request_leader`), but a `PATCH` attempting to change its `status` affected **zero rows** — `prayer_requests_leader_select` has no corresponding update/delete policy, so a leader's write is silently filtered out by RLS exactly as designed, not rejected with an error.
- **Non-admin, non-leader denied entirely**: a plain member's query for the review list returned an empty array.

One subtlety discovered during this verification, not a bug in the policies themselves: requesting `Prefer: return=representation` on an anonymous insert (what Supabase's Dart client's `.select()` chains onto an insert) makes PostgREST try to read the just-inserted row back under `prayer_requests_self_select`, which can never match a null `user_id` — this surfaces as an RLS error on the insert response even though the row itself was written successfully. The actual app code never chains `.select()` on this insert (confirmed), and a defensive comment was added to `PrayerRequestsRemoteDataSource.insertPrayerRequest` so a future edit doesn't reintroduce it. See `BUGS_FIXED.md`.

## Sample data inserted this phase

Three `prayer_requests` rows: one non-anonymous, tagged to the existing "Worship Team" ministry (from the seeded "Macveren" account); one fully anonymous (`user_id: null`); one non-anonymous, untagged (from the seeded "Phase4 Debug" account). During live verification, the ministry-tagged row was moved through the full admin workflow — set to `answered` with a reply — leaving it as a realistic example of a completed request in the seed data. **This is placeholder content**, not the client's real prayer request history — see `KNOWN_ISSUES.md`.
