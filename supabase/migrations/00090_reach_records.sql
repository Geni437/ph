-- Awaken Reach Release C: a view-only team role, extra fields per person and
-- team activity for admins. Re-runnable.

-- ------------------------------------------------------------------ viewer role
alter table public.follow_up_team
  add column if not exists role text not null default 'member';
alter table public.follow_up_team drop constraint if exists follow_up_team_role_check;
alter table public.follow_up_team add constraint follow_up_team_role_check
  check (role in ('member','viewer'));

-- Admins, and team members who may change things (not viewers).
create or replace function public.is_follow_up_editor()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
      or exists (select 1 from public.follow_up_team t where t.user_id = auth.uid() and t.role = 'member');
$$;
revoke all on function public.is_follow_up_editor() from public, anon;
grant execute on function public.is_follow_up_editor() to authenticated;

-- Used only by the team's write functions, so viewers are refused there.
create or replace function public.reach_require_member()
returns void language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_follow_up_editor() then
    raise exception 'not allowed to change follow-ups' using errcode = '42501';
  end if;
end $$;
revoke all on function public.reach_require_member() from public, anon, authenticated;

drop policy if exists "reach_people_member_insert" on public.reach_people;
create policy "reach_people_member_insert" on public.reach_people for insert to authenticated
  with check (public.is_follow_up_editor());
drop policy if exists "reach_people_member_update" on public.reach_people;
create policy "reach_people_member_update" on public.reach_people for update to authenticated
  using (public.is_follow_up_editor()) with check (public.is_follow_up_editor());
drop policy if exists "reach_followups_member_insert" on public.reach_followups;
create policy "reach_followups_member_insert" on public.reach_followups for insert to authenticated
  with check (public.is_follow_up_editor() and by = auth.uid());
drop policy if exists "reach_followups_author_update" on public.reach_followups;
create policy "reach_followups_author_update" on public.reach_followups for update to authenticated
  using (by = auth.uid() and public.is_follow_up_editor())
  with check (by = auth.uid() and public.is_follow_up_editor());
drop policy if exists "reach_followups_author_delete" on public.reach_followups;
create policy "reach_followups_author_delete" on public.reach_followups for delete to authenticated
  using (by = auth.uid() and public.is_follow_up_editor());

create or replace function public.reach_me()
returns json language sql stable security definer set search_path = public as $$
  select json_build_object(
    'id', p.id,
    'display_name', p.display_name,
    'is_admin', p.role = 'admin',
    'on_team', exists (select 1 from public.follow_up_team t where t.user_id = p.id),
    'role', coalesce((select t.role from public.follow_up_team t where t.user_id = p.id), 'member')
  )
  from public.profiles p
  where p.id = auth.uid();
$$;
revoke all on function public.reach_me() from public, anon;
grant execute on function public.reach_me() to authenticated;

-- Rule 1 never gives people to a viewer.
create or replace function public.reach_rule_assign()
returns trigger language plpgsql security definer set search_path = public as $$
declare r public.reach_rules; v_to uuid; v_name text;
begin
  select * into r from public.reach_rules where id;
  if r is null or not r.assign_on then return null; end if;
  if r.assign_to is not null and exists (select 1 from public.follow_up_team t where t.user_id = r.assign_to and t.role = 'member') then
    v_to := r.assign_to;
  else
    select t.user_id into v_to
      from public.follow_up_team t
      left join public.reach_people p
        on p.assigned_to = t.user_id and p.id <> new.id
       and public.reach_before_cutoff(p.stage_id, r.cutoff_stage_id)
     where t.role = 'member'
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

-- --------------------------------------------------------------- extra fields
create table if not exists public.reach_fields (
  id       uuid primary key default gen_random_uuid(),
  name     text not null check (char_length(trim(name)) between 1 and 40),
  type     text not null check (type in ('text','number','date','yesno','choice')),
  options  text[] not null default '{}',
  position int not null default 0
);

create table if not exists public.reach_person_values (
  person_id  uuid not null references public.reach_people (id) on delete cascade,
  field_id   uuid not null references public.reach_fields (id) on delete cascade,
  value      text not null check (char_length(value) between 1 and 500),
  updated_by uuid default auth.uid() references public.profiles (id) on delete set null,
  updated_at timestamptz not null default now(),
  primary key (person_id, field_id)
);

alter table public.reach_fields enable row level security;
alter table public.reach_person_values enable row level security;
drop policy if exists reach_fields_member_select on public.reach_fields;
create policy reach_fields_member_select on public.reach_fields
  for select to authenticated using (public.is_follow_up_member());
drop policy if exists reach_fields_admin_all on public.reach_fields;
create policy reach_fields_admin_all on public.reach_fields for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
drop policy if exists reach_person_values_member_select on public.reach_person_values;
create policy reach_person_values_member_select on public.reach_person_values
  for select to authenticated using (public.is_follow_up_member());
drop policy if exists reach_person_values_admin_delete on public.reach_person_values;
create policy reach_person_values_admin_delete on public.reach_person_values
  for delete to authenticated using (public.is_admin(auth.uid()));

-- Sets (or, when empty, clears) one field for a person, checked against its type.
create or replace function public.reach_set_value(p_e164 text, p_field uuid, p_value text)
returns void language plpgsql security definer set search_path = public as $$
declare v_person uuid; f public.reach_fields; v text;
begin
  perform public.reach_require_member();
  v_person := public.reach_person_by_number(p_e164);
  select * into f from public.reach_fields where id = p_field;
  if f.id is null then raise exception 'no such field' using errcode = '22023'; end if;
  v := nullif(trim(coalesce(p_value, '')), '');
  if v is null then
    delete from public.reach_person_values where person_id = v_person and field_id = p_field;
    return;
  end if;
  if char_length(v) > 500 then raise exception 'value too long' using errcode = '22001'; end if;
  if f.type = 'number' and v !~ '^-?[0-9]+([.][0-9]+)?$' then
    raise exception 'not a number' using errcode = '22023';
  elsif f.type = 'date' then
    begin
      v := to_char(v::date, 'YYYY-MM-DD');
    exception when others then
      raise exception 'not a date' using errcode = '22007';
    end;
  elsif f.type = 'yesno' and v not in ('yes','no') then
    raise exception 'not yes or no' using errcode = '22023';
  elsif f.type = 'choice' and not (v = any(f.options)) then
    raise exception 'not one of the choices' using errcode = '22023';
  end if;
  insert into public.reach_person_values (person_id, field_id, value)
  values (v_person, p_field, v)
  on conflict (person_id, field_id) do update
    set value = excluded.value, updated_by = auth.uid(), updated_at = now();
end $$;
revoke all on function public.reach_set_value(text, uuid, text) from public, anon;
grant execute on function public.reach_set_value(text, uuid, text) to authenticated;

-- The snapshot is for the whole team, viewers included, and now carries fields.
create or replace function public.reach_journey_snapshot()
returns json language plpgsql stable security definer set search_path = public as $$
declare v json;
begin
  if not public.is_follow_up_member() then
    raise exception 'not on the follow-up team' using errcode = '42501';
  end if;
  select json_build_object(
    'labels', coalesce((select json_agg(json_build_object('id', id, 'name', name, 'color', color, 'position', position) order by position, name) from public.reach_labels), '[]'),
    'fields', coalesce((select json_agg(json_build_object('id', id, 'name', name, 'type', type, 'options', options, 'position', position) order by position, name) from public.reach_fields), '[]'),
    'values', coalesce((select json_agg(json_build_object('e164', r.e164, 'field_id', v.field_id, 'value', v.value))
      from public.reach_person_values v join public.reach_people r on r.id = v.person_id), '[]'),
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

-- ------------------------------------------------------------- team activity
create or replace function public.reach_team_activity(p_from date, p_to date)
returns json language plpgsql stable security definer set search_path = public as $$
declare v json; v_today date := (now() at time zone 'Africa/Windhoek')::date;
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'admins only' using errcode = '42501';
  end if;
  select coalesce(json_agg(x order by x.name), '[]') into v from (
    select t.user_id as id, coalesce(p.display_name, '') as name, t.role,
      (select count(*) from public.reach_followups f
        where f."by" = t.user_id
          and (f.created_at at time zone 'Africa/Windhoek')::date between p_from and p_to) as logged,
      (select count(distinct f.person_id) from public.reach_followups f
        where f."by" = t.user_id
          and (f.created_at at time zone 'Africa/Windhoek')::date between p_from and p_to) as contacted,
      (select count(*) from public.reach_plan_tasks k
        where k.done_by = t.user_id and k.done_at is not null
          and (k.done_at at time zone 'Africa/Windhoek')::date between p_from and p_to) as steps_done,
      (select count(*) from public.reach_plan_tasks k
         join public.reach_person_plans pp on pp.id = k.person_plan_id
         join public.reach_people r on r.id = k.person_id
        where r.assigned_to = t.user_id and pp.stopped_at is null
          and k.done_at is null and k.skipped_at is null and k.due_on < v_today) as overdue,
      (select count(*) from public.reach_people r where r.assigned_to = t.user_id) as assigned
    from public.follow_up_team t
    join public.profiles p on p.id = t.user_id) x;
  return v;
end $$;
revoke all on function public.reach_team_activity(date, date) from public, anon;
grant execute on function public.reach_team_activity(date, date) to authenticated;
