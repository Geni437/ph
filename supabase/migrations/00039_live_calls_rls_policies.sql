-- Live Calls / Video Ministry RLS. Every policy here that needs to read a
-- table's own rows for something other than the row being checked goes
-- through a security-definer helper (is_admin, or the two new helpers
-- below) rather than a raw inline subquery on that same table — a raw
-- self-reference is exactly what caused the infinite-recursion bug fixed
-- in 00037_fix_profiles_update_own_recursion.sql.

-- call_requests: requester + admin-wide, no third actor.
alter table public.call_requests enable row level security;

create policy "call_requests_self_select" on public.call_requests
  for select to authenticated using (auth.uid() = requester_id);

-- A member may request a call, always landing on 'pending' — only an
-- admin can move it to 'approved'/'declined'.
create policy "call_requests_self_insert" on public.call_requests
  for insert to authenticated
  with check (auth.uid() = requester_id and status = 'pending');

-- A requester may cancel their own not-yet-started request, and nothing
-- else about the row (the with check pins status to 'cancelled' only).
create policy "call_requests_self_cancel" on public.call_requests
  for update to authenticated
  using (auth.uid() = requester_id and status in ('pending', 'approved') and call_started_at is null)
  with check (auth.uid() = requester_id and status = 'cancelled');

-- Any admin sees/decides/assigns/reschedules any request on the
-- dashboard. This is deliberately broader than "may join the room" —
-- that tighter, per-request check lives in the mint-agora-token Edge
-- Function, not here.
create policy "call_requests_admin_all" on public.call_requests
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- group_calls: browsable by everyone, admin-authored.
alter table public.group_calls enable row level security;

create policy "group_calls_select_authenticated" on public.group_calls
  for select to authenticated using (true);

create policy "group_calls_admin_all" on public.group_calls
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- group_call_participants: the real recursion-discipline test case — a
-- policy here needs to check this SAME table for a different row/user
-- than the one being written, so it goes through a security-definer
-- helper rather than an inline subquery.
create or replace function public.group_call_is_open(gc_id uuid)
returns boolean
language sql
security definer
stable
as $$
  select coalesce((select is_open from public.group_calls where id = gc_id), false);
$$;

create or replace function public.is_approved_group_call_participant(gc_id uuid, uid uuid)
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.group_call_participants
    where group_call_id = gc_id and user_id = uid and status = 'approved'
  );
$$;

alter table public.group_call_participants enable row level security;

create policy "group_call_participants_self_select" on public.group_call_participants
  for select to authenticated using (auth.uid() = user_id);

-- An approved participant may see their session's other approved
-- participants (for the roster) — via the helper, never a raw self-join.
create policy "group_call_participants_fellow_select" on public.group_call_participants
  for select to authenticated
  using (status = 'approved' and public.is_approved_group_call_participant(group_call_id, auth.uid()));

-- Join directly (status lands on 'approved') if the session is open,
-- otherwise 'pending' awaiting admin approval — enforced server-side via
-- the helper so a client can't just insert an 'approved' row for a
-- private session.
create policy "group_call_participants_self_insert" on public.group_call_participants
  for insert to authenticated
  with check (
    auth.uid() = user_id
    and status = (case when public.group_call_is_open(group_call_id) then 'approved' else 'pending' end)
  );

-- Leaving isn't a status — it deletes the row outright, same as
-- ministry_members.
create policy "group_call_participants_self_leave" on public.group_call_participants
  for delete to authenticated using (auth.uid() = user_id);

create policy "group_call_participants_admin_all" on public.group_call_participants
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- New, narrowly-scoped `profiles` policy — additive, OR'd with every
-- existing profiles policy (same shape as profiles_select_ministry_leaders
-- from 00014). Members currently cannot read any admin's profile row at
-- all; this is required so a member can pick "which admin" to request a
-- call with, and so their own call detail screen can show the assigned
-- admin's name. Safe: it only reads the TARGET row's own `role` column,
-- no is_admin() call chained in, no self-reference back onto the row
-- being checked — not the pattern that caused 00037's bug.
create policy "profiles_select_admin_staff" on public.profiles
  for select to authenticated
  using (role = 'admin');
