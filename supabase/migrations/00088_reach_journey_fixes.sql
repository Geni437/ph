-- Awaken Reach: visitor journey fixes after review. Re-runnable.
--  * The number lookup is only for the journey functions, not for clients
--    (it would tell any signed-in account whether a number is on the list).
--  * One active plan per person, even when two phones start one at once.
--  * A plan and its steps save in one call (no half-saved plan, no
--    duplicate when a save is retried).

revoke execute on function public.reach_person_by_number(text) from authenticated;
revoke execute on function public.reach_require_member() from authenticated;

-- Older duplicates (if any) keep only the newest active plan.
update public.reach_person_plans pp set stopped_at = now()
 where pp.stopped_at is null
   and exists (select 1 from public.reach_person_plans q
                where q.person_id = pp.person_id and q.stopped_at is null
                  and (q.started_on, q.id) > (pp.started_on, pp.id));
create unique index if not exists reach_person_plans_one_active
  on public.reach_person_plans (person_id) where stopped_at is null;

create or replace function public.reach_start_plan(p_e164 text, p_plan uuid, p_started_on date, p_client_id uuid)
returns void language plpgsql security definer set search_path = public as $$
declare v_person uuid; v_name text; v_pp uuid;
begin
  perform public.reach_require_member();
  v_person := public.reach_person_by_number(p_e164);
  -- One start at a time per person.
  perform 1 from public.reach_people where id = v_person for update;
  if exists (select 1 from public.reach_person_plans where client_id = p_client_id) then return; end if;
  select name into v_name from public.reach_plans where id = p_plan;
  if v_name is null then
    raise exception 'no such plan' using errcode = '22023';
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

create or replace function public.reach_save_plan(p_id uuid, p_name text, p_active boolean, p_steps jsonb)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin(auth.uid()) then
    raise exception 'admins only' using errcode = '42501';
  end if;
  insert into public.reach_plans (id, name, active) values (p_id, trim(p_name), p_active)
  on conflict (id) do update set name = excluded.name, active = excluded.active;
  delete from public.reach_plan_steps where plan_id = p_id;
  insert into public.reach_plan_steps (plan_id, position, day_offset, kind, text, message_id)
  select p_id, (e.ord - 1)::int, (e.s->>'day_offset')::int, e.s->>'kind', trim(e.s->>'text'),
         nullif(e.s->>'message_id', '')::uuid
    from jsonb_array_elements(coalesce(p_steps, '[]'::jsonb)) with ordinality as e(s, ord);
end $$;

revoke all on function public.reach_save_plan(uuid, text, boolean, jsonb) from public, anon;
grant execute on function public.reach_save_plan(uuid, text, boolean, jsonb) to authenticated;
revoke all on function public.reach_start_plan(text, uuid, date, uuid) from public, anon;
grant execute on function public.reach_start_plan(text, uuid, date, uuid) to authenticated;
