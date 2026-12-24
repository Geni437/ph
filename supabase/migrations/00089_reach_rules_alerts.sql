-- Awaken Reach Release B: three fixed rules and alerts. Nothing here messages
-- a person: rules assign, start plans and alert the team. Re-runnable.

-- ---------------------------------------------------------------- rules (one row)
create table if not exists public.reach_rules (
  id              boolean primary key default true check (id),
  assign_on       boolean not null default false,
  assign_to       uuid references public.profiles (id) on delete set null,
  label_plan_on   boolean not null default false,
  label_id        uuid references public.reach_labels (id) on delete set null,
  plan_id         uuid references public.reach_plans (id) on delete set null,
  no_contact_on   boolean not null default false,
  no_contact_days int not null default 7 check (no_contact_days between 1 and 90),
  cutoff_stage_id uuid references public.reach_stages (id) on delete set null,
  updated_at      timestamptz not null default now()
);
insert into public.reach_rules (id) values (true) on conflict (id) do nothing;

alter table public.reach_rules enable row level security;
drop policy if exists reach_rules_admin_select on public.reach_rules;
create policy reach_rules_admin_select on public.reach_rules
  for select to authenticated using (public.is_admin(auth.uid()));
drop policy if exists reach_rules_admin_update on public.reach_rules;
create policy reach_rules_admin_update on public.reach_rules
  for update to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- ---------------------------------------------------------------------- alerts
create table if not exists public.reach_alerts (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references public.profiles (id) on delete cascade,
  kind       text not null check (kind in ('assigned','no_contact')),
  person_id  uuid references public.reach_people (id) on delete cascade,
  title      text not null,
  body       text not null default '',
  created_at timestamptz not null default now(),
  read_at    timestamptz
);
create index if not exists reach_alerts_user on public.reach_alerts (user_id, created_at desc);
create index if not exists reach_alerts_person on public.reach_alerts (person_id, kind, created_at desc);

alter table public.reach_alerts enable row level security;
drop policy if exists reach_alerts_own_select on public.reach_alerts;
create policy reach_alerts_own_select on public.reach_alerts
  for select to authenticated using (user_id = auth.uid() and public.is_follow_up_member());

-- Rule runs show on the person's timeline.
alter table public.reach_person_events drop constraint if exists reach_person_events_kind_check;
alter table public.reach_person_events add constraint reach_person_events_kind_check
  check (kind in ('stage','label_on','label_off','plan_start','plan_stop','assigned','no_contact'));

-- ------------------------------------------------------------ plan start (shared)
-- Stops any running plan, then starts p_plan. Callers lock the person first.
create or replace function public.reach_start_plan_core(
  p_person uuid, p_plan uuid, p_started_on date, p_client_id uuid, p_detail jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare v_name text; v_pp uuid;
begin
  select name into v_name from public.reach_plans where id = p_plan;
  if v_name is null then
    raise exception 'no such plan' using errcode = '22023';
  end if;
  update public.reach_person_plans set stopped_at = now()
   where person_id = p_person and stopped_at is null;
  insert into public.reach_person_plans (client_id, person_id, plan_id, plan_name, started_on)
  values (p_client_id, p_person, p_plan, v_name, p_started_on)
  returning id into v_pp;
  insert into public.reach_plan_tasks (person_plan_id, person_id, position, due_on, kind, text, message_text)
  select v_pp, p_person, s.position, p_started_on + s.day_offset, s.kind, s.text, m.body
    from public.reach_plan_steps s
    left join public.reach_messages m on m.id = s.message_id
   where s.plan_id = p_plan;
  insert into public.reach_person_events (client_id, person_id, kind, detail)
  values (p_client_id, p_person, 'plan_start',
          jsonb_build_object('plan_id', p_plan, 'plan_name', v_name) || coalesce(p_detail, '{}'))
  on conflict (client_id) do nothing;
end $$;

create or replace function public.reach_start_plan(p_e164 text, p_plan uuid, p_started_on date, p_client_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare v_person uuid;
begin
  perform public.reach_require_member();
  v_person := public.reach_person_by_number(p_e164);
  -- One start at a time per person.
  perform 1 from public.reach_people where id = v_person for update;
  if exists (select 1 from public.reach_person_plans where client_id = p_client_id) then return; end if;
  perform public.reach_start_plan_core(v_person, p_plan, p_started_on, p_client_id, '{}');
end $$;

-- --------------------------------------------------------------- rule helpers
-- True when the person is still before the cutoff stage (or there's no cutoff).
create or replace function public.reach_before_cutoff(p_stage uuid, p_cutoff uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select p_cutoff is null or p_stage is null
      or not exists (select 1 from public.reach_stages c where c.id = p_cutoff)
      or coalesce((select s.position from public.reach_stages s where s.id = p_stage), -1)
         < (select c.position from public.reach_stages c where c.id = p_cutoff);
$$;

-- Rule 1: a new person goes to the fixed member, else the team member with the
-- fewest open people. Overrides whoever added them.
create or replace function public.reach_rule_assign()
returns trigger language plpgsql security definer set search_path = public as $$
declare r public.reach_rules; v_to uuid; v_name text;
begin
  select * into r from public.reach_rules where id;
  if r is null or not r.assign_on then return null; end if;
  if r.assign_to is not null and exists (select 1 from public.follow_up_team t where t.user_id = r.assign_to) then
    v_to := r.assign_to;
  else
    select t.user_id into v_to
      from public.follow_up_team t
      left join public.reach_people p
        on p.assigned_to = t.user_id and p.id <> new.id
       and public.reach_before_cutoff(p.stage_id, r.cutoff_stage_id)
     group by t.user_id, t.added_at
     order by count(p.id), t.added_at, t.user_id
     limit 1;
  end if;
  if v_to is null then return null; end if;
  update public.reach_people set assigned_to = v_to where id = new.id;
  select coalesce(display_name, '') into v_name from public.profiles where id = v_to;
  insert into public.reach_person_events (person_id, kind, detail)
  values (new.id, 'assigned', jsonb_build_object('by_rule', true, 'to', v_to, 'to_name', v_name));
  return null;
end $$;

drop trigger if exists reach_people_rule_assign on public.reach_people;
create trigger reach_people_rule_assign after insert on public.reach_people
  for each row execute function public.reach_rule_assign();

-- An alert for whoever a person is given to (not when you take them yourself;
-- on insert with rule 1 on, the rule's own update raises it).
create or replace function public.reach_alert_assigned()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.assigned_to is null then return null; end if;
  if tg_op = 'UPDATE' and old.assigned_to is not distinct from new.assigned_to then return null; end if;
  if new.assigned_to = auth.uid() then return null; end if;
  if tg_op = 'INSERT' and exists (select 1 from public.reach_rules where id and assign_on) then return null; end if;
  insert into public.reach_alerts (user_id, kind, person_id, title, body)
  values (new.assigned_to, 'assigned', new.id, 'New person for you', new.name);
  return null;
end $$;

drop trigger if exists reach_people_alert_assigned on public.reach_people;
create trigger reach_people_alert_assigned after insert or update of assigned_to on public.reach_people
  for each row execute function public.reach_alert_assigned();

-- Rule 2: the chosen label starts the chosen plan, unless a plan is running.
create or replace function public.reach_rule_label_plan()
returns trigger language plpgsql security definer set search_path = public as $$
declare r public.reach_rules;
begin
  select * into r from public.reach_rules where id;
  if r is null or not r.label_plan_on or r.label_id is distinct from new.label_id or r.plan_id is null then
    return null;
  end if;
  if not exists (select 1 from public.reach_plans where id = r.plan_id and active) then return null; end if;
  perform 1 from public.reach_people where id = new.person_id for update;
  if exists (select 1 from public.reach_person_plans where person_id = new.person_id and stopped_at is null) then
    return null;
  end if;
  perform public.reach_start_plan_core(new.person_id, r.plan_id,
    (now() at time zone 'Africa/Windhoek')::date, gen_random_uuid(), jsonb_build_object('by_rule', true));
  return null;
end $$;

drop trigger if exists reach_person_labels_rule_plan on public.reach_person_labels;
create trigger reach_person_labels_rule_plan after insert on public.reach_person_labels
  for each row execute function public.reach_rule_label_plan();

-- Rule 3 (daily): admins hear about assigned people nobody has contacted in
-- N days, at most once per person per N days.
create or replace function public.reach_run_no_contact()
returns void language plpgsql security definer set search_path = public as $$
declare r public.reach_rules; p record;
begin
  select * into r from public.reach_rules where id;
  if r is null or not r.no_contact_on then return; end if;
  for p in
    select pe.id, pe.name, coalesce(pr.display_name, '') as who
      from public.reach_people pe
      left join public.profiles pr on pr.id = pe.assigned_to
     where pe.assigned_to is not null
       and public.reach_before_cutoff(pe.stage_id, r.cutoff_stage_id)
       and coalesce((select max(f.created_at) from public.reach_followups f where f.person_id = pe.id), pe.created_at)
           < now() - make_interval(days => r.no_contact_days)
       and not exists (select 1 from public.reach_alerts a
                        where a.person_id = pe.id and a.kind = 'no_contact'
                          and a.created_at > now() - make_interval(days => r.no_contact_days))
  loop
    insert into public.reach_alerts (user_id, kind, person_id, title, body)
    select pr.id, 'no_contact', p.id,
           'No contact in ' || r.no_contact_days || ' days',
           p.name || case when p.who <> '' then ' · ' || p.who else '' end
      from public.profiles pr where pr.role = 'admin';
    insert into public.reach_person_events (person_id, "by", kind, detail)
    values (p.id, null, 'no_contact', jsonb_build_object('days', r.no_contact_days));
  end loop;
end $$;

-- ------------------------------------------------------------ alerts for the app
create or replace function public.reach_my_alerts()
returns json language sql stable security definer set search_path = public as $$
  select coalesce(json_agg(x order by x.created_at desc), '[]') from (
    select a.id, a.kind, p.e164, p.name as person_name, a.title, a.body, a.created_at, a.read_at
      from public.reach_alerts a
      left join public.reach_people p on p.id = a.person_id
     where a.user_id = auth.uid() and public.is_follow_up_member()
       and a.created_at > now() - interval '60 days'
     order by a.created_at desc
     limit 200) x;
$$;

create or replace function public.reach_mark_alerts_read(p_ids uuid[])
returns void language sql security definer set search_path = public as $$
  update public.reach_alerts set read_at = now()
   where user_id = auth.uid() and id = any(p_ids) and read_at is null;
$$;

do $$
declare f text;
begin
  foreach f in array array['reach_my_alerts()', 'reach_mark_alerts_read(uuid[])',
                           'reach_start_plan(text, uuid, date, uuid)'] loop
    execute format('revoke all on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
  foreach f in array array['reach_start_plan_core(uuid, uuid, date, uuid, jsonb)',
                           'reach_before_cutoff(uuid, uuid)', 'reach_rule_assign()',
                           'reach_alert_assigned()', 'reach_rule_label_plan()',
                           'reach_run_no_contact()'] loop
    execute format('revoke all on function public.%s from public, anon, authenticated', f);
  end loop;
end $$;

-- ------------------------------------------------------------------ daily job
create extension if not exists pg_cron with schema pg_catalog;
do $$
begin
  perform cron.unschedule(jobid) from cron.job where jobname = 'reach-no-contact';
  -- 07:00 in Namibia (UTC+2).
  perform cron.schedule('reach-no-contact', '0 5 * * *', 'select public.reach_run_no_contact()');
end $$;
