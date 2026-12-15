-- Prayer requests, v2 (spec: docs/superpowers/specs/2026-12-15-community-features-design.md).
--
-- Every request now belongs to the member who asked, so they can follow it
-- even when they asked anonymously. "Anonymous" hides the name from other
-- members only; pastors (admins) always see who asked. A request can also be
-- shared on the community prayer wall, where members tap "I prayed".
-- Members read the wall only through prayer_wall(), which returns a display
-- name and nothing else from profiles.
--
-- The table was empty when this ran, as were the old prayer_wall_* tables
-- this replaces.

-- 1. Requests: an owner always, two statuses, wall sharing.
alter table public.prayer_requests
  drop constraint if exists prayer_requests_anonymity_consistent;

alter table public.prayer_requests
  drop constraint if exists prayer_requests_status_check;
update public.prayer_requests set status = 'pending' where status in ('received', 'praying');
alter table public.prayer_requests
  alter column status set default 'pending',
  add constraint prayer_requests_status_check check (status in ('pending', 'answered')),
  add column if not exists share_on_wall boolean not null default false,
  add column if not exists wall_hidden boolean not null default false,
  add column if not exists answered_at timestamptz;

create index if not exists prayer_requests_wall_idx
  on public.prayer_requests (created_at desc)
  where share_on_wall and not wall_hidden;
create index if not exists prayer_requests_user_idx
  on public.prayer_requests (user_id, created_at desc);

drop policy if exists "prayer_requests_self_insert" on public.prayer_requests;
drop policy if exists "prayer_requests_leader_select" on public.prayer_requests;
drop policy if exists "profiles_select_by_prayer_request_leader" on public.profiles;

create policy "prayer_requests_owner_insert" on public.prayer_requests
  for insert to authenticated
  with check (user_id = auth.uid() and status = 'pending' and admin_reply is null and not wall_hidden);

-- A member may withdraw a request until the pastors answer it.
create policy "prayer_requests_owner_delete_pending" on public.prayer_requests
  for delete to authenticated
  using (user_id = auth.uid() and status = 'pending');

-- (prayer_requests_self_select and prayer_requests_admin_all stay as they are.)

-- 2. "I prayed": one per member per request, taken back by deleting it.
create table if not exists public.prayer_request_prayers (
  request_id  uuid not null references public.prayer_requests (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (request_id, user_id)
);
create index if not exists prayer_request_prayers_user_idx on public.prayer_request_prayers (user_id);

alter table public.prayer_request_prayers enable row level security;

-- Members can't read other members' requests, so the policy asks this
-- definer function whether the request is on the wall.
create or replace function public.prayer_request_on_wall(p_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from prayer_requests r where r.id = p_id and r.share_on_wall and not r.wall_hidden);
$$;
revoke all on function public.prayer_request_on_wall(uuid) from public, anon;
grant execute on function public.prayer_request_on_wall(uuid) to authenticated;

create policy "prayer_request_prayers_owner_insert" on public.prayer_request_prayers
  for insert to authenticated
  with check (user_id = auth.uid() and public.prayer_request_on_wall(request_id));
create policy "prayer_request_prayers_owner_select" on public.prayer_request_prayers
  for select to authenticated using (user_id = auth.uid());
create policy "prayer_request_prayers_owner_delete" on public.prayer_request_prayers
  for delete to authenticated using (user_id = auth.uid());
create policy "prayer_request_prayers_admin_select" on public.prayer_request_prayers
  for select to authenticated using (public.is_admin(auth.uid()));

-- 3. The old wall, replaced by sharing a request. Both tables were empty.
drop policy if exists "profiles_select_by_wall_post_author" on public.profiles;
drop table if exists public.prayer_wall_reactions;
drop table if exists public.prayer_wall_posts;

-- 4. The wall members read: newest first, names only when not anonymous.
create or replace function public.prayer_wall(p_limit int default 30, p_before timestamptz default null)
returns table (
  id uuid,
  message text,
  status text,
  created_at timestamptz,
  display_name text,
  prayed_count int,
  i_prayed boolean,
  is_mine boolean
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise insufficient_privilege using message = 'Sign in to see the prayer wall';
  end if;
  return query
    select r.id,
           r.message,
           r.status,
           r.created_at,
           case when r.is_anonymous then null else p.display_name end,
           (select count(*)::int from prayer_request_prayers x where x.request_id = r.id),
           exists (select 1 from prayer_request_prayers x where x.request_id = r.id and x.user_id = auth.uid()),
           r.user_id is not distinct from auth.uid()
    from prayer_requests r
    left join profiles p on p.id = r.user_id
    where r.share_on_wall
      and not r.wall_hidden
      and (p_before is null or r.created_at < p_before)
    order by r.created_at desc
    limit least(greatest(coalesce(p_limit, 30), 1), 100);
end;
$$;

-- 5. How many prayed, for the asker's own requests and for the pastors.
create or replace function public.prayer_request_counts(p_ids uuid[])
returns table (request_id uuid, prayed_count int)
language sql
stable
security definer
set search_path = public
as $$
  select r.id, (select count(*)::int from prayer_request_prayers x where x.request_id = r.id)
  from prayer_requests r
  where r.id = any (p_ids)
    and (r.user_id = auth.uid() or public.is_admin(auth.uid()));
$$;

revoke all on function public.prayer_wall(int, timestamptz) from public, anon;
revoke all on function public.prayer_request_counts(uuid[]) from public, anon;
grant execute on function public.prayer_wall(int, timestamptz) to authenticated;
grant execute on function public.prayer_request_counts(uuid[]) to authenticated;
