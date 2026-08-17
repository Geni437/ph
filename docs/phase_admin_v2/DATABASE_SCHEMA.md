# Admin Dashboard v2 — Database Schema

Five migrations, all additive — no destructive changes, no changes to any existing table's write policies. All applied to the live project earlier this build (before this session's continuation began) and re-confirmed present via the app's own live queries during this session's on-device verification pass (see `TEST_REPORT.md`).

## `00030_create_church_settings.sql`

```sql
create table public.church_settings (
  id             uuid primary key default gen_random_uuid(),
  church_name    text not null check (char_length(trim(church_name)) between 1 and 120),
  address        text, phone text, email text, website_url text,
  facebook_url   text, instagram_url text, youtube_url text,
  about_text     text, logo_url text,
  updated_at     timestamptz not null default now()
);
insert into public.church_settings (church_name) values ('Awaken City Church');
create trigger trg_church_settings_set_updated_at before update on public.church_settings
  for each row execute function public.set_updated_at();
```
A singleton row — same shape `live_stream_status` established. `updateChurchSettingsRow` in the app's datasource issues an unconditional `UPDATE` with no `.eq()` filter, mirroring `updateLiveStreamStatusRow`'s existing pattern exactly. Neither table has a database-level constraint enforcing "exactly one row" — see `KNOWN_ISSUES.md`.

## `00031_church_settings_rls_policies.sql`

```sql
alter table public.church_settings enable row level security;
create policy "church_settings_select_authenticated" on public.church_settings for select to authenticated using (true);
create policy "church_settings_admin_all" on public.church_settings for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```
Same authenticated-read/admin-write shape every Church Hub table uses. `church_settings_select_authenticated` was added in anticipation of a future member-facing About/Contact screen — none was built this session (out of scope; only the admin Settings form consumes this table today).

## `00032_create_notifications.sql`

```sql
create table public.notifications (
  id             uuid primary key default gen_random_uuid(),
  title          text not null check (char_length(trim(title)) between 1 and 120),
  body           text not null check (char_length(trim(body)) > 0),
  target_role    public.user_role,               -- null = every authenticated user
  scheduled_for  timestamptz not null default now(),
  created_by     uuid references public.profiles (id),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create trigger trg_notifications_set_updated_at before update on public.notifications
  for each row execute function public.set_updated_at();
```
In-app broadcast only — no Firebase/FCM integration exists anywhere in this app, per the client's explicit choice. `target_role` reuses the existing `public.user_role` enum (`member`/`admin`); a null value means "everyone."

## `00033_notifications_rls_policies.sql`

```sql
alter table public.notifications enable row level security;
create policy "notifications_select_authenticated" on public.notifications
  for select to authenticated
  using (
    scheduled_for <= now()
    and (target_role is null or target_role = (select p.role from public.profiles p where p.id = auth.uid()))
  );
create policy "notifications_admin_all" on public.notifications for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```
A member sees only notifications that are actually due (`scheduled_for` has passed) and either untargeted or targeted at their own role — an admin's future-scheduled drafts and other-role broadcasts are invisible to a member, exactly like a real notification inbox should behave. An admin sees and manages everything, including drafts not yet due. **No member-facing screen reads this table yet** — see `KNOWN_ISSUES.md`.

## `00034_add_fund_campaign_fields.sql`

```sql
alter table public.funds
  add column goal_amount_cents integer,
  add column campaign_ends_at timestamptz;
```
Nullable, additive — existing funds keep working as plain giving categories; setting a goal turns one into a lightweight tracked campaign (`FundX.isCampaign => goalAmountCents != null`). No RLS change needed — `funds_admin_all` (existing since the phase that created `funds`) already covers all columns including these two new ones.

## No new admin-write policy needed for any content type this build touched

Sermons, Events, Announcements, Daily Content, Prayer Focus, Service Times, Live Stream Status, Ministries, Bible Study Courses/Lessons, and Funds all already carried an `admin_all` (or equivalent all-command admin) RLS policy from the phase that originally created them. Every "admin authoring" method added to these repositories this build (`createSermon`, `updateEvent`, `deleteMinistry`, etc.) writes through RLS that already existed — the gap this build closed was the missing in-app authoring **UI**, not missing database permissions, exactly the pattern `docs/phase_admin/DATABASE_SCHEMA.md` established for the original eight catalog tables.

## Two new count-only queries, no new RLS

- **`profiles` total/new-this-week counts** (`AdminOverviewRemoteDataSource`) — plain `.select().count(CountOption.exact)` queries against `profiles`, covered by the same admin-read access `profiles_select_admin` (Phase 1) already grants; no new policy needed.
- **`ministry_members` pending-count across every ministry** (`MinistriesRemoteDataSource.getPendingMembershipCount()`) — a count-only query with no `ministry_id` filter, cheaper than fetching every ministry's member rows just to count the pending ones. Covered by the existing `ministry_members` admin-read policy; the leader-scoped read policy doesn't apply to admins, who already see every ministry's rows.

## `admin-list-users` Edge Function (pre-existing this session, pagination fixed — see `BUGS_FIXED.md`)

Uses the service-role key server-side to read `auth.users` (email, `created_at`, `last_sign_in_at` — invisible to a normal RLS-scoped client query) joined with `profiles(display_name, avatar_url, role)`, after verifying the caller's JWT resolves to `profiles.role = 'admin'`. Read-only — role changes still go through the normal `profiles` RLS-scoped update (`profiles_update_admin`, unchanged since Phase 1), no privileged write happens in the function.
