-- Events v2: staff publish events; members (and signed-out visitors) see the
-- published ones; signed-in members answer Going (with up to 10 guests) or
-- Can't go; staff see who answered and tick who came. Members only ever see
-- counts, never names. Both tables were empty when this ran.

-- events ---------------------------------------------------------------
alter table public.events
  add column if not exists address text,
  add column if not exists map_url text,
  add column if not exists is_published boolean not null default false;

alter table public.events
  add constraint events_map_url_is_web check (map_url is null or map_url ~* '^https?://');

create index if not exists idx_events_published_starts on public.events (is_published, starts_at);

drop policy if exists "events_select_authenticated" on public.events;
create policy "events_select_published" on public.events
  for select to anon, authenticated using (is_published);
-- events_admin_all (from 00006) stays: staff read and write everything.

-- event_rsvps ------------------------------------------------------------
alter table public.event_rsvps
  add column if not exists attended boolean not null default false;

alter table public.event_rsvps
  add constraint event_rsvps_guest_range check (guest_count between 0 and 10),
  add constraint event_rsvps_guests_only_when_going check (status = 'going' or guest_count = 0);

drop policy if exists "event_rsvps_owner_all" on public.event_rsvps;

create policy "event_rsvps_owner_select" on public.event_rsvps
  for select to authenticated using (user_id = auth.uid());

create policy "event_rsvps_owner_insert" on public.event_rsvps
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (select 1 from public.events e where e.id = event_id and e.is_published)
  );

create policy "event_rsvps_owner_update" on public.event_rsvps
  for update to authenticated
  using (user_id = auth.uid())
  with check (
    user_id = auth.uid()
    and exists (select 1 from public.events e where e.id = event_id and e.is_published)
  );

create policy "event_rsvps_owner_delete" on public.event_rsvps
  for delete to authenticated using (user_id = auth.uid());

create policy "event_rsvps_admin_all" on public.event_rsvps
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- Only staff decide who came, and when an answer was first given.
create or replace function public.event_rsvps_member_guard()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin(auth.uid()) then
    if tg_op = 'INSERT' then
      new.attended := false;
      new.created_at := now();
    else
      new.attended := old.attended;
      new.created_at := old.created_at;
    end if;
  end if;
  return new;
end;
$$;

revoke all on function public.event_rsvps_member_guard() from public, anon, authenticated;

drop trigger if exists trg_event_rsvps_member_guard on public.event_rsvps;
create trigger trg_event_rsvps_member_guard
  before insert or update on public.event_rsvps
  for each row execute function public.event_rsvps_member_guard();

-- Counts for members: how many are going and how many guests they bring.
create or replace function public.event_going_counts(p_ids uuid[])
returns table (event_id uuid, going int, guests int)
language sql
stable
security definer
set search_path = public
as $$
  select e.id,
         count(r.id) filter (where r.status = 'going')::int,
         coalesce(sum(r.guest_count) filter (where r.status = 'going'), 0)::int
  from public.events e
  left join public.event_rsvps r on r.event_id = e.id
  where e.id = any (p_ids) and e.is_published
  group by e.id;
$$;

revoke all on function public.event_going_counts(uuid[]) from public;
grant execute on function public.event_going_counts(uuid[]) to anon, authenticated;

-- The attendee list for staff, with the email from auth.users.
create or replace function public.admin_event_attendees(p_event_id uuid)
returns table (
  rsvp_id uuid, user_id uuid, display_name text, email text, phone text,
  status text, guest_count int, attended boolean, answered_at timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'admins only' using errcode = '42501';
  end if;
  return query
    select r.id, r.user_id, p.display_name, u.email::text, p.phone,
           r.status, r.guest_count, r.attended, r.updated_at
    from public.event_rsvps r
    left join public.profiles p on p.id = r.user_id
    left join auth.users u on u.id = r.user_id
    where r.event_id = p_event_id
    order by r.status, p.display_name nulls last;
end;
$$;

revoke all on function public.admin_event_attendees(uuid) from public, anon;
grant execute on function public.admin_event_attendees(uuid) to authenticated;
