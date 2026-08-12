# Phase 1 — Database Schema

All schema lives as versioned SQL in `supabase/migrations/`. **No live Supabase project exists yet** — these migrations have been reviewed by hand for correctness but not applied to a real or local Postgres instance (see `KNOWN_ISSUES.md`).

## `profiles` (`00001_create_profiles.sql`)

```sql
create type public.user_role as enum ('member', 'admin');

create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  display_name  text not null check (char_length(trim(display_name)) between 1 and 80),
  avatar_url    text,
  role          public.user_role not null default 'member',
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
```

One row per authenticated user, 1:1 with `auth.users` via the shared `id`. `role` defaults to `member`; promotion to `admin` must be explicit (see RLS below). No `email`/`phone` columns — those already live on `auth.users`, and duplicating them risks sync drift.

## `updated_at` trigger (`00002_profiles_updated_at_trigger.sql`)

```sql
create or replace function public.set_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end; $$;

create trigger trg_profiles_set_updated_at
  before update on public.profiles for each row execute function public.set_updated_at();
```

`set_updated_at()` is generic (not profile-specific by name) so future tables can reuse it.

## RLS policies (`00003_profiles_rls_policies.sql`)

```sql
alter table public.profiles enable row level security;

create or replace function public.is_admin(uid uuid) returns boolean
language sql security definer stable as $$
  select exists (select 1 from public.profiles p where p.id = uid and p.role = 'admin');
$$;

create policy "profiles_select_own" on public.profiles for select to authenticated
  using (auth.uid() = id);

create policy "profiles_update_own" on public.profiles for update to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id and (role = (select p.role from public.profiles p where p.id = auth.uid()) or public.is_admin(auth.uid())));

create policy "profiles_insert_own" on public.profiles for insert to authenticated
  with check (auth.uid() = id);

create policy "profiles_select_admin" on public.profiles for select to authenticated
  using (public.is_admin(auth.uid()));

create policy "profiles_update_admin" on public.profiles for update to authenticated
  using (public.is_admin(auth.uid()));
```

- `is_admin()` is `security definer` specifically so it can be called from within a policy on `profiles` itself without RLS self-recursion.
- `profiles_update_own`'s `with check` blocks a member from self-promoting to `admin` via a client-side update.
- No `delete` policy — a profile is only removable via the `auth.users` cascade, never directly by a client.

## Auto-provisioning trigger (`00004_handle_new_user_trigger.sql`) — new this phase

```sql
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  chosen_name text;
begin
  chosen_name := nullif(trim(new.raw_user_meta_data ->> 'display_name'), '');
  if chosen_name is null then
    chosen_name := split_part(new.email, '@', 1);
  end if;

  insert into public.profiles (id, display_name)
  values (new.id, chosen_name);

  return new;
end;
$$;

create trigger trg_handle_new_user
  after insert on auth.users
  for each row
  execute function public.handle_new_user();
```

**Why a trigger and not a client-side insert after `signUp()`:** Supabase's default email-confirmation flow means the client has no authenticated session immediately after `signUp()` returns, so a client-side insert into `profiles` would fail the `profiles_insert_own` RLS policy (`auth.uid() = id`) until the user actually confirms their email and signs in. Running this as a `security definer` trigger on `auth.users` bypasses RLS entirely — safe here because it only ever inserts a single row scoped to the exact new user's `id`.

**Cross-file contract:** `raw_user_meta_data ->> 'display_name'` must exactly match the key `AuthRemoteDataSource.signUp` passes in its `data:` map (`{'display_name': displayName}`, in `lib/features/auth/data/datasources/auth_remote_datasource.dart`). If that key is ever renamed on the Dart side, this migration must be updated too — the compiler won't catch the mismatch.

**Hardening note (not applied, flagged for awareness):** `is_admin()` in `00003` doesn't pin `search_path`, unlike `handle_new_user()` here. Pinning `search_path` on `security definer` functions guards against search-path-hijacking attacks. Worth a follow-up migration once Phase 2 is underway, but out of scope for this phase since it means editing an already-shipped migration file rather than adding a new one.
