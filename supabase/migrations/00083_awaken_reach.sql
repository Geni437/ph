-- Awaken Reach (the church's outreach phone app): a follow-up team chosen by
-- admins, the people they follow up, what they did and what happened, and
-- WhatsApp bulk sends (written only by the reach-wa-* Edge Functions).
-- Follow-ups are private to the team: every policy goes through
-- is_follow_up_member() (team members and admins).

create table if not exists public.follow_up_team (
  user_id  uuid primary key references public.profiles (id) on delete cascade,
  added_by uuid references public.profiles (id) on delete set null,
  added_at timestamptz not null default now()
);

create or replace function public.is_follow_up_member()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
      or exists (select 1 from public.follow_up_team t where t.user_id = auth.uid());
$$;

create or replace function public.reach_me()
returns json
language sql
stable
security definer
set search_path = public
as $$
  select json_build_object(
    'id', p.id,
    'display_name', p.display_name,
    'is_admin', p.role = 'admin',
    'on_team', exists (select 1 from public.follow_up_team t where t.user_id = p.id)
  )
  from public.profiles p
  where p.id = auth.uid();
$$;

revoke all on function public.is_follow_up_member() from public, anon;
revoke all on function public.reach_me() from public, anon;
grant execute on function public.is_follow_up_member() to authenticated;
grant execute on function public.reach_me() to authenticated;

create table if not exists public.reach_people (
  id            uuid primary key default gen_random_uuid(),
  e164          text not null unique,
  name          text not null check (char_length(trim(name)) between 1 and 120),
  whatsapp_name text,
  assigned_to   uuid references public.profiles (id) on delete set null,
  remind_at     timestamptz,
  created_by    uuid default auth.uid() references public.profiles (id) on delete set null,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create table if not exists public.reach_followups (
  id         uuid primary key default gen_random_uuid(),
  person_id  uuid not null references public.reach_people (id) on delete cascade,
  by         uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  kind       text not null check (kind in ('call','prayer','sms','whatsapp','visit','church','bulk_sms','bulk_whatsapp')),
  outcomes   text[] not null default '{}',
  note       text check (note is null or char_length(note) <= 2000),
  created_at timestamptz not null default now(),
  client_id  uuid unique
);
create index if not exists reach_followups_person on public.reach_followups (person_id, created_at desc);

create table if not exists public.reach_wa_jobs (
  id         uuid primary key default gen_random_uuid(),
  created_by uuid default auth.uid() references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  total      int not null,
  state      text not null default 'running'
);

create table if not exists public.reach_wa_messages (
  id         bigserial primary key,
  job_id     uuid not null references public.reach_wa_jobs (id) on delete cascade,
  e164       text not null,
  body       text not null,
  state      text not null default 'queued'
             check (state in ('queued','sending','sent','delivered','read','failed')),
  wamid      text unique,
  error      text,
  updated_at timestamptz not null default now()
);
create index if not exists reach_wa_messages_job on public.reach_wa_messages (job_id, state, id);

create or replace function public.reach_touch_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at := now(); return new; end $$;

drop trigger if exists reach_people_touch on public.reach_people;
create trigger reach_people_touch before update on public.reach_people
  for each row execute function public.reach_touch_updated_at();
drop trigger if exists reach_wa_messages_touch on public.reach_wa_messages;
create trigger reach_wa_messages_touch before update on public.reach_wa_messages
  for each row execute function public.reach_touch_updated_at();

alter table public.follow_up_team    enable row level security;
alter table public.reach_people      enable row level security;
alter table public.reach_followups   enable row level security;
alter table public.reach_wa_jobs     enable row level security;
alter table public.reach_wa_messages enable row level security;

-- follow_up_team: admins manage; members may see their own row.
drop policy if exists "follow_up_team_admin_all" on public.follow_up_team;
create policy "follow_up_team_admin_all" on public.follow_up_team for all to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));
drop policy if exists "follow_up_team_self_select" on public.follow_up_team;
create policy "follow_up_team_self_select" on public.follow_up_team for select to authenticated
  using (user_id = auth.uid());

-- reach_people: the team reads, adds and updates; admins delete.
drop policy if exists "reach_people_member_select" on public.reach_people;
create policy "reach_people_member_select" on public.reach_people for select to authenticated
  using (public.is_follow_up_member());
drop policy if exists "reach_people_member_insert" on public.reach_people;
create policy "reach_people_member_insert" on public.reach_people for insert to authenticated
  with check (public.is_follow_up_member());
drop policy if exists "reach_people_member_update" on public.reach_people;
create policy "reach_people_member_update" on public.reach_people for update to authenticated
  using (public.is_follow_up_member()) with check (public.is_follow_up_member());
drop policy if exists "reach_people_admin_delete" on public.reach_people;
create policy "reach_people_admin_delete" on public.reach_people for delete to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

-- reach_followups: the team reads all and logs as themselves; authors edit
-- their own; admins everything.
drop policy if exists "reach_followups_member_select" on public.reach_followups;
create policy "reach_followups_member_select" on public.reach_followups for select to authenticated
  using (public.is_follow_up_member());
drop policy if exists "reach_followups_member_insert" on public.reach_followups;
create policy "reach_followups_member_insert" on public.reach_followups for insert to authenticated
  with check (public.is_follow_up_member() and by = auth.uid());
drop policy if exists "reach_followups_author_update" on public.reach_followups;
create policy "reach_followups_author_update" on public.reach_followups for update to authenticated
  using (by = auth.uid() and public.is_follow_up_member())
  with check (by = auth.uid() and public.is_follow_up_member());
drop policy if exists "reach_followups_author_delete" on public.reach_followups;
create policy "reach_followups_author_delete" on public.reach_followups for delete to authenticated
  using (by = auth.uid() and public.is_follow_up_member());
drop policy if exists "reach_followups_admin_all" on public.reach_followups;
create policy "reach_followups_admin_all" on public.reach_followups for all to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

-- WhatsApp: the sender and admins read; only the service role writes.
drop policy if exists "reach_wa_jobs_owner_select" on public.reach_wa_jobs;
create policy "reach_wa_jobs_owner_select" on public.reach_wa_jobs for select to authenticated
  using (created_by = auth.uid()
         or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));
drop policy if exists "reach_wa_messages_owner_select" on public.reach_wa_messages;
create policy "reach_wa_messages_owner_select" on public.reach_wa_messages for select to authenticated
  using (exists (select 1 from public.reach_wa_jobs j where j.id = job_id
                 and (j.created_by = auth.uid()
                      or exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))));

-- The team sees each other's names (authors, assignees).
drop policy if exists "profiles_select_follow_up_team" on public.profiles;
create policy "profiles_select_follow_up_team" on public.profiles for select to authenticated
  using (public.is_follow_up_member());
