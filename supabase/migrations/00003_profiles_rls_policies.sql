alter table public.profiles enable row level security;

-- security definer so this can be called from within a policy on
-- `profiles` itself without RLS self-recursion.
create or replace function public.is_admin(uid uuid)
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = uid and p.role = 'admin'
  );
$$;

-- Every authenticated user may read their own profile row.
create policy "profiles_select_own"
  on public.profiles
  for select
  to authenticated
  using (auth.uid() = id);

-- Every authenticated user may update their own profile row, but cannot
-- change their own role unless they are already an admin.
create policy "profiles_update_own"
  on public.profiles
  for update
  to authenticated
  using (auth.uid() = id)
  with check (
    auth.uid() = id
    and (
      role = (select p.role from public.profiles p where p.id = auth.uid())
      or public.is_admin(auth.uid())
    )
  );

-- A user may insert exactly one profile row for themselves.
create policy "profiles_insert_own"
  on public.profiles
  for insert
  to authenticated
  with check (auth.uid() = id);

-- Admins may read every profile.
create policy "profiles_select_admin"
  on public.profiles
  for select
  to authenticated
  using (public.is_admin(auth.uid()));

-- Admins may update every profile (e.g. promoting roles, moderation).
create policy "profiles_update_admin"
  on public.profiles
  for update
  to authenticated
  using (public.is_admin(auth.uid()));

-- No delete policy: a profile is only removable via the auth.users cascade,
-- never directly by a client role.
