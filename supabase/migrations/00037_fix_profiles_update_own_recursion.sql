-- profiles_update_own's WITH CHECK queried public.profiles directly from
-- within a policy defined on public.profiles itself. Unlike is_admin()
-- (security definer, so it's an opaque boundary the planner doesn't expand),
-- this raw self-reference makes Postgres's RLS recursion guard treat it as
-- infinite recursion structurally, regardless of whether it would actually
-- terminate at runtime -- confirmed live via "infinite recursion detected
-- in policy for relation profiles" when an admin changed another member's
-- role (profiles_update_admin's WITH CHECK falls back to combining with
-- every other UPDATE policy on the table, including this one).
create or replace function public.profile_role(uid uuid)
returns public.user_role
language sql
security definer
stable
as $$
  select role from public.profiles where id = uid;
$$;

drop policy if exists "profiles_update_own" on public.profiles;

create policy "profiles_update_own"
  on public.profiles
  for update
  to authenticated
  using (auth.uid() = id)
  with check (
    auth.uid() = id
    and (
      role = public.profile_role(auth.uid())
      or public.is_admin(auth.uid())
    )
  );
