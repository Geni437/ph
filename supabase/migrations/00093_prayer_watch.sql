-- Awaken Prayer Watch, part 1: weekend watches, their slots and prayer points.
-- The office builds and assigns watches on the desktop admin; members read
-- published watches. Live state lives on the church server, not here.

create table public.pw_watches (
  id            uuid primary key default gen_random_uuid(),
  title         text not null check (char_length(trim(title)) between 1 and 80),
  focus         text check (focus is null or char_length(focus) <= 200),
  starts_at     timestamptz not null,
  ends_at       timestamptz not null,
  slot_minutes  int not null default 60 check (slot_minutes in (30, 60)),
  status        text not null default 'draft' check (status in ('draft', 'published')),
  created_by    uuid references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  check (ends_at > starts_at),
  check (ends_at - starts_at <= interval '7 days')
);

create table public.pw_slots (
  id         uuid primary key default gen_random_uuid(),
  watch_id   uuid not null references public.pw_watches (id) on delete cascade,
  starts_at  timestamptz not null,
  ends_at    timestamptz not null,
  member_id  uuid references public.profiles (id) on delete set null,
  unique (watch_id, starts_at),
  check (ends_at > starts_at)
);
create index pw_slots_watch_idx on public.pw_slots (watch_id, starts_at);
create index pw_slots_member_idx on public.pw_slots (member_id);

create table public.pw_prayer_points (
  id        uuid primary key default gen_random_uuid(),
  slot_id   uuid not null references public.pw_slots (id) on delete cascade,
  position  int not null default 0,
  body      text not null check (char_length(trim(body)) between 1 and 200)
);
create index pw_points_slot_idx on public.pw_prayer_points (slot_id, position);

create or replace function public.pw_touch_updated_at() returns trigger
language plpgsql as $$ begin new.updated_at := now(); return new; end $$;
create trigger pw_watches_touch before update on public.pw_watches
  for each row execute function public.pw_touch_updated_at();

-- Creates the missing slots for the watch's span and removes slots outside it.
-- Refuses to drop assigned slots unless p_confirm. Returns the slot count.
create or replace function public.pw_generate_slots(p_watch uuid, p_confirm boolean default false)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  w public.pw_watches;
  step interval;
  assigned int;
  total int;
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'only admins can build a watch' using errcode = '42501';
  end if;
  select * into w from public.pw_watches where id = p_watch;
  if not found then raise exception 'watch not found'; end if;
  step := make_interval(mins => w.slot_minutes);

  select count(*) into assigned from public.pw_slots s
  where s.watch_id = p_watch and s.member_id is not null
    and (s.starts_at < w.starts_at or s.ends_at > w.ends_at
         or s.ends_at - s.starts_at <> step
         or extract(epoch from (s.starts_at - w.starts_at))::bigint % (w.slot_minutes * 60) <> 0);
  if assigned > 0 and not p_confirm then
    raise exception 'assigned slots would be removed: %', assigned;
  end if;

  delete from public.pw_slots s
  where s.watch_id = p_watch
    and (s.starts_at < w.starts_at or s.ends_at > w.ends_at
         or s.ends_at - s.starts_at <> step
         or extract(epoch from (s.starts_at - w.starts_at))::bigint % (w.slot_minutes * 60) <> 0);

  insert into public.pw_slots (watch_id, starts_at, ends_at)
  select p_watch, g, g + step
  from generate_series(w.starts_at, w.ends_at - step, step) as g
  on conflict (watch_id, starts_at) do nothing;

  select count(*) into total from public.pw_slots where watch_id = p_watch;
  return total;
end $$;
revoke all on function public.pw_generate_slots(uuid, boolean) from public;
grant execute on function public.pw_generate_slots(uuid, boolean) to authenticated;

alter table public.pw_watches enable row level security;
alter table public.pw_slots enable row level security;
alter table public.pw_prayer_points enable row level security;

create policy pw_watches_read on public.pw_watches for select to authenticated
  using (status = 'published' or public.is_admin(auth.uid()));
create policy pw_watches_admin on public.pw_watches for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy pw_slots_read on public.pw_slots for select to authenticated
  using (exists (select 1 from public.pw_watches w where w.id = watch_id
                 and (w.status = 'published' or public.is_admin(auth.uid()))));
create policy pw_slots_admin on public.pw_slots for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

create policy pw_points_read on public.pw_prayer_points for select to authenticated
  using (exists (select 1 from public.pw_slots s join public.pw_watches w on w.id = s.watch_id
                 where s.id = slot_id and (w.status = 'published' or public.is_admin(auth.uid()))));
create policy pw_points_write on public.pw_prayer_points for all to authenticated
  using (public.is_admin(auth.uid())
         or exists (select 1 from public.pw_slots s where s.id = slot_id and s.member_id = auth.uid()))
  with check (public.is_admin(auth.uid())
         or exists (select 1 from public.pw_slots s where s.id = slot_id and s.member_id = auth.uid()));

-- Members see the names of people assigned in published watches (same
-- pattern as the other profiles_select_by_* policies).
create policy profiles_select_by_pw_slot on public.profiles for select to authenticated
  using (exists (select 1 from public.pw_slots s join public.pw_watches w on w.id = s.watch_id
                 where s.member_id = profiles.id and w.status = 'published'));

grant select, insert, update, delete on public.pw_watches, public.pw_slots, public.pw_prayer_points to authenticated;
