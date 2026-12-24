-- Awaken Reach: visitor journey (labels, stages, plans, message library).
-- Team actions go through security-definer functions keyed by number, so a
-- person added offline on a phone still lands on the right row. Re-runnable.

-- ---------------------------------------------------------------- setup lists
create table if not exists public.reach_labels (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(trim(name)) between 1 and 40),
  color      bigint not null default 4279203438,
  position   int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.reach_stages (
  id       uuid primary key default gen_random_uuid(),
  name     text not null check (char_length(trim(name)) between 1 and 40),
  position int not null default 0
);

create table if not exists public.reach_messages (
  id         uuid primary key default gen_random_uuid(),
  title      text not null check (char_length(trim(title)) between 1 and 40),
  body       text not null check (char_length(trim(body)) between 1 and 1000),
  position   int not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.reach_plans (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(trim(name)) between 1 and 60),
  active     boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.reach_plan_steps (
  id         uuid primary key default gen_random_uuid(),
  plan_id    uuid not null references public.reach_plans (id) on delete cascade,
  position   int not null,
  day_offset int not null check (day_offset between 0 and 365),
  kind       text not null check (kind in ('call','sms','whatsapp','visit','prayer','other')),
  text       text not null check (char_length(trim(text)) between 1 and 200),
  message_id uuid references public.reach_messages (id) on delete set null
);
create index if not exists reach_plan_steps_plan on public.reach_plan_steps (plan_id, position);

alter table public.reach_people
  add column if not exists stage_id uuid references public.reach_stages (id) on delete set null;

-- ------------------------------------------------------------- person tables
create table if not exists public.reach_person_labels (
  person_id uuid not null references public.reach_people (id) on delete cascade,
  label_id  uuid not null references public.reach_labels (id) on delete cascade,
  added_by  uuid default auth.uid() references public.profiles (id) on delete set null,
  added_at  timestamptz not null default now(),
  primary key (person_id, label_id)
);

create table if not exists public.reach_person_plans (
  id         uuid primary key default gen_random_uuid(),
  client_id  uuid not null unique,
  person_id  uuid not null references public.reach_people (id) on delete cascade,
  plan_id    uuid references public.reach_plans (id) on delete set null,
  plan_name  text not null,
  started_on date not null,
  started_by uuid default auth.uid() references public.profiles (id) on delete set null,
  stopped_at timestamptz
);
create index if not exists reach_person_plans_person on public.reach_person_plans (person_id);

create table if not exists public.reach_plan_tasks (
  id             uuid primary key default gen_random_uuid(),
  person_plan_id uuid not null references public.reach_person_plans (id) on delete cascade,
  person_id      uuid not null references public.reach_people (id) on delete cascade,
  position       int not null,
  due_on         date not null,
  kind           text not null,
  text           text not null,
  message_text   text,
  done_at        timestamptz,
  skipped_at     timestamptz,
  done_by        uuid references public.profiles (id) on delete set null,
  unique (person_plan_id, position)
);
create index if not exists reach_plan_tasks_person on public.reach_plan_tasks (person_id, due_on);

create table if not exists public.reach_person_events (
  id         uuid primary key default gen_random_uuid(),
  client_id  uuid unique,
  person_id  uuid not null references public.reach_people (id) on delete cascade,
  by         uuid default auth.uid() references public.profiles (id) on delete set null,
  kind       text not null check (kind in ('stage','label_on','label_off','plan_start','plan_stop')),
  detail     jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create index if not exists reach_person_events_person on public.reach_person_events (person_id, created_at desc);

-- ------------------------------------------------------------------------ RLS
alter table public.reach_labels        enable row level security;
alter table public.reach_stages        enable row level security;
alter table public.reach_messages      enable row level security;
alter table public.reach_plans         enable row level security;
alter table public.reach_plan_steps    enable row level security;
alter table public.reach_person_labels enable row level security;
alter table public.reach_person_plans  enable row level security;
alter table public.reach_plan_tasks    enable row level security;
alter table public.reach_person_events enable row level security;

do $$
declare t text;
begin
  foreach t in array array['reach_labels','reach_stages','reach_plans','reach_plan_steps'] loop
    execute format('drop policy if exists %I on public.%I', t || '_member_select', t);
    execute format('create policy %I on public.%I for select to authenticated using (public.is_follow_up_member())', t || '_member_select', t);
    execute format('drop policy if exists %I on public.%I', t || '_admin_all', t);
    execute format('create policy %I on public.%I for all to authenticated using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()))', t || '_admin_all', t);
  end loop;
  foreach t in array array['reach_person_labels','reach_person_plans','reach_plan_tasks','reach_person_events'] loop
    execute format('drop policy if exists %I on public.%I', t || '_member_select', t);
    execute format('create policy %I on public.%I for select to authenticated using (public.is_follow_up_member())', t || '_member_select', t);
    execute format('drop policy if exists %I on public.%I', t || '_admin_delete', t);
    execute format('create policy %I on public.%I for delete to authenticated using (public.is_admin(auth.uid()))', t || '_admin_delete', t);
  end loop;
end $$;

drop policy if exists reach_messages_select on public.reach_messages;
create policy reach_messages_select on public.reach_messages
  for select to authenticated using (true);
drop policy if exists reach_messages_admin_all on public.reach_messages;
create policy reach_messages_admin_all on public.reach_messages
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- ------------------------------------------------------------------ functions
create or replace function public.reach_require_member()
returns void language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_follow_up_member() then
    raise exception 'not on the follow-up team' using errcode = '42501';
  end if;
end $$;

create or replace function public.reach_person_by_number(p_e164 text)
returns uuid language plpgsql stable security definer set search_path = public as $$
declare v uuid;
begin
  select id into v from public.reach_people where e164 = p_e164;
  if v is null then
    raise exception 'no person with that number' using errcode = 'P0002';
  end if;
  return v;
end $$;

create or replace function public.reach_set_stage(p_e164 text, p_stage uuid, p_client_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare v_person uuid; v_name text;
begin
  perform public.reach_require_member();
  if exists (select 1 from public.reach_person_events where client_id = p_client_id) then return; end if;
  v_person := public.reach_person_by_number(p_e164);
  if p_stage is not null then
    select name into v_name from public.reach_stages where id = p_stage;
    if v_name is null then p_stage := null; end if;
  end if;
  update public.reach_people set stage_id = p_stage, updated_at = now() where id = v_person;
  insert into public.reach_person_events (client_id, person_id, kind, detail)
  values (p_client_id, v_person, 'stage', jsonb_build_object('stage_id', p_stage, 'stage_name', v_name))
  on conflict (client_id) do nothing;
end $$;

create or replace function public.reach_set_label(p_e164 text, p_label uuid, p_on boolean, p_client_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare v_person uuid; v_name text;
begin
  perform public.reach_require_member();
  if exists (select 1 from public.reach_person_events where client_id = p_client_id) then return; end if;
  v_person := public.reach_person_by_number(p_e164);
  select name into v_name from public.reach_labels where id = p_label;
  if v_name is null then return; end if;
  if p_on then
    insert into public.reach_person_labels (person_id, label_id) values (v_person, p_label)
    on conflict do nothing;
  else
    delete from public.reach_person_labels where person_id = v_person and label_id = p_label;
  end if;
  insert into public.reach_person_events (client_id, person_id, kind, detail)
  values (p_client_id, v_person, case when p_on then 'label_on' else 'label_off' end,
          jsonb_build_object('label_id', p_label, 'label_name', v_name))
  on conflict (client_id) do nothing;
end $$;

create or replace function public.reach_start_plan(p_e164 text, p_plan uuid, p_started_on date, p_client_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare v_person uuid; v_name text; v_pp uuid;
begin
  perform public.reach_require_member();
  if exists (select 1 from public.reach_person_plans where client_id = p_client_id) then return; end if;
  v_person := public.reach_person_by_number(p_e164);
  select name into v_name from public.reach_plans where id = p_plan;
  if v_name is null then
    raise exception 'no such plan' using errcode = 'P0002';
  end if;
  update public.reach_person_plans set stopped_at = now()
   where person_id = v_person and stopped_at is null;
  insert into public.reach_person_plans (client_id, person_id, plan_id, plan_name, started_on)
  values (p_client_id, v_person, p_plan, v_name, p_started_on)
  returning id into v_pp;
  insert into public.reach_plan_tasks (person_plan_id, person_id, position, due_on, kind, text, message_text)
  select v_pp, v_person, s.position, p_started_on + s.day_offset, s.kind, s.text, m.body
    from public.reach_plan_steps s
    left join public.reach_messages m on m.id = s.message_id
   where s.plan_id = p_plan;
  insert into public.reach_person_events (client_id, person_id, kind, detail)
  values (p_client_id, v_person, 'plan_start', jsonb_build_object('plan_id', p_plan, 'plan_name', v_name))
  on conflict (client_id) do nothing;
end $$;

create or replace function public.reach_stop_plan(p_client_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare v_pp record;
begin
  perform public.reach_require_member();
  select * into v_pp from public.reach_person_plans where client_id = p_client_id;
  if v_pp.id is null or v_pp.stopped_at is not null then return; end if;
  update public.reach_person_plans set stopped_at = now() where id = v_pp.id;
  insert into public.reach_person_events (client_id, person_id, kind, detail)
  values (md5(p_client_id::text || 'stop')::uuid, v_pp.person_id, 'plan_stop',
          jsonb_build_object('plan_id', v_pp.plan_id, 'plan_name', v_pp.plan_name))
  on conflict (client_id) do nothing;
end $$;

create or replace function public.reach_set_task(p_plan_client_id uuid, p_position int, p_state text)
returns void language plpgsql security definer set search_path = public as $$
begin
  perform public.reach_require_member();
  if p_state not in ('done','skipped') then
    raise exception 'bad state' using errcode = '22023';
  end if;
  update public.reach_plan_tasks t
     set done_at    = case when p_state = 'done' then now() else t.done_at end,
         skipped_at = case when p_state = 'skipped' then now() else t.skipped_at end,
         done_by    = auth.uid()
    from public.reach_person_plans pp
   where pp.client_id = p_plan_client_id and t.person_plan_id = pp.id
     and t.position = p_position and t.done_at is null and t.skipped_at is null;
end $$;

-- A follow-up of a step's kind ticks the earliest open step of that kind that is due.
create or replace function public.reach_tick_plan_task()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_task uuid;
begin
  if new.kind not in ('call','sms','whatsapp','visit','prayer') then return new; end if;
  select t.id into v_task
    from public.reach_plan_tasks t
    join public.reach_person_plans pp on pp.id = t.person_plan_id
   where t.person_id = new.person_id and pp.stopped_at is null
     and t.kind = new.kind and t.done_at is null and t.skipped_at is null
     and t.due_on <= (new.created_at at time zone 'Africa/Windhoek')::date
   order by t.due_on, t.position
   limit 1;
  if v_task is not null then
    update public.reach_plan_tasks set done_at = new.created_at, done_by = new."by" where id = v_task;
  end if;
  return new;
end $$;

drop trigger if exists reach_followups_tick_plan on public.reach_followups;
create trigger reach_followups_tick_plan after insert on public.reach_followups
  for each row execute function public.reach_tick_plan_task();

create or replace function public.reach_journey_snapshot()
returns json language plpgsql stable security definer set search_path = public as $$
declare v json;
begin
  perform public.reach_require_member();
  select json_build_object(
    'labels', coalesce((select json_agg(json_build_object('id', id, 'name', name, 'color', color, 'position', position) order by position, name) from public.reach_labels), '[]'),
    'stages', coalesce((select json_agg(json_build_object('id', id, 'name', name, 'position', position) order by position, name) from public.reach_stages), '[]'),
    'plans', coalesce((select json_agg(json_build_object(
        'id', p.id, 'name', p.name, 'active', p.active,
        'steps', coalesce((select json_agg(json_build_object('id', s.id, 'position', s.position, 'day_offset', s.day_offset, 'kind', s.kind, 'text', s.text, 'message_id', s.message_id) order by s.position) from public.reach_plan_steps s where s.plan_id = p.id), '[]')
      ) order by p.name) from public.reach_plans p), '[]'),
    'people', coalesce((select json_agg(json_build_object(
        'e164', r.e164, 'stage_id', r.stage_id,
        'label_ids', coalesce((select json_agg(l.label_id) from public.reach_person_labels l where l.person_id = r.id), '[]')))
      from public.reach_people r
      where r.stage_id is not null or exists (select 1 from public.reach_person_labels l where l.person_id = r.id)), '[]'),
    'person_plans', coalesce((select json_agg(json_build_object(
        'client_id', pp.client_id, 'e164', r.e164, 'plan_id', pp.plan_id, 'plan_name', pp.plan_name,
        'started_on', pp.started_on, 'stopped_at', pp.stopped_at))
      from public.reach_person_plans pp join public.reach_people r on r.id = pp.person_id), '[]'),
    'tasks', coalesce((select json_agg(json_build_object(
        'plan_client_id', pp.client_id, 'position', t.position, 'e164', r.e164, 'due_on', t.due_on,
        'kind', t.kind, 'text', t.text, 'message_text', t.message_text,
        'state', case when t.done_at is not null then 'done' when t.skipped_at is not null then 'skipped' else 'open' end))
      from public.reach_plan_tasks t
      join public.reach_person_plans pp on pp.id = t.person_plan_id
      join public.reach_people r on r.id = t.person_id), '[]'),
    'events', coalesce((select json_agg(e) from (
        select json_build_object('id', ev.id, 'client_id', ev.client_id, 'e164', r.e164,
               'by_name', coalesce(pr.display_name, ''), 'kind', ev.kind, 'detail', ev.detail,
               'created_at', ev.created_at) as e
          from public.reach_person_events ev
          join public.reach_people r on r.id = ev.person_id
          left join public.profiles pr on pr.id = ev."by"
         order by ev.created_at desc limit 5000) x), '[]')
  ) into v;
  return v;
end $$;

do $$
declare f text;
begin
  foreach f in array array[
    'reach_require_member()', 'reach_person_by_number(text)',
    'reach_set_stage(text, uuid, uuid)', 'reach_set_label(text, uuid, boolean, uuid)',
    'reach_start_plan(text, uuid, date, uuid)', 'reach_stop_plan(uuid)',
    'reach_set_task(uuid, int, text)', 'reach_journey_snapshot()'] loop
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
  revoke all on function public.reach_tick_plan_task() from public, anon, authenticated;
end $$;

-- ---------------------------------------------------------------------- seeds
do $$
declare v_plan uuid; v_welcome uuid;
begin
  if not exists (select 1 from public.reach_stages) then
    insert into public.reach_stages (name, position) values
      ('Visitor', 0), ('Came back', 1), ('New believer', 2), ('Foundation class', 3),
      ('Baptised', 4), ('Member', 5), ('Serving', 6);
  end if;
  if not exists (select 1 from public.reach_labels) then
    insert into public.reach_labels (name, color, position) values
      ('First-time visitor', 4279203438, 0), ('Needs prayer', 4280640491, 1),
      ('Youth', 4286331629, 2), ('Wants to serve', 4292552567, 3);
  end if;
  if not exists (select 1 from public.reach_messages) then
    insert into public.reach_messages (title, body, position) values
      ('Welcome', 'Hi {name}, thank you for visiting Awaken City Church. You are welcome back any time. God bless!', 0),
      ('Service reminder', 'Hi {name}, a reminder that our service starts Sunday at 09:00. See you there!', 1),
      ('Prayer', 'Hi {name}, we are praying for you this week. If there is anything you would like prayer for, reply to this message. God bless!', 2);
  end if;
  if not exists (select 1 from public.reach_plans) then
    select id into v_welcome from public.reach_messages where title = 'Welcome' order by position limit 1;
    insert into public.reach_plans (name) values ('New visitor') returning id into v_plan;
    insert into public.reach_plan_steps (plan_id, position, day_offset, kind, text, message_id) values
      (v_plan, 0, 1, 'call', 'Call to say thank you for visiting', null),
      (v_plan, 1, 3, 'whatsapp', 'Send the welcome message', v_welcome),
      (v_plan, 2, 7, 'call', 'Invite them to Sunday service', null);
  end if;
end $$;
