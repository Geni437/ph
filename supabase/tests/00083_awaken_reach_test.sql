-- Policy tests for 00083_awaken_reach. Run inside a rolled-back transaction:
--   node tool/supabase_sql.mjs --rollback supabase/tests/00083_awaken_reach_test.sql
-- Creates three throwaway users: admin A, team member T, outsider O.

insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('00000000-0000-4000-a000-00000000000a', 'reach-a@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Admin A"}'),
  ('00000000-0000-4000-a000-00000000000b', 'reach-t@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Team T"}'),
  ('00000000-0000-4000-a000-00000000000c', 'reach-o@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Out O"}');
update public.profiles set role = 'admin' where id = '00000000-0000-4000-a000-00000000000a';
insert into public.follow_up_team (user_id, added_by)
  values ('00000000-0000-4000-a000-00000000000b', '00000000-0000-4000-a000-00000000000a');

create or replace function pg_temp.act_as(uid uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end $$;

-- Membership
select pg_temp.act_as('00000000-0000-4000-a000-00000000000a');
do $$ begin if not public.is_follow_up_member() then raise exception 'FAIL: admin is member'; end if; end $$;
reset role;
select pg_temp.act_as('00000000-0000-4000-a000-00000000000c');
do $$ begin if public.is_follow_up_member() then raise exception 'FAIL: outsider is not member'; end if; end $$;
reset role;

-- Team member writes
select pg_temp.act_as('00000000-0000-4000-a000-00000000000b');
do $$ begin if not public.is_follow_up_member() then raise exception 'FAIL: team is member'; end if; end $$;
insert into public.reach_people (id, e164, name) values ('00000000-0000-4000-b000-000000000001', '+264811111111', 'Visitor 1');
insert into public.reach_followups (person_id, kind, outcomes, note, client_id)
  values ('00000000-0000-4000-b000-000000000001', 'call', '{coming}', 'Coming Sunday', gen_random_uuid());
do $$ begin
  if (select by from public.reach_followups
       where person_id = '00000000-0000-4000-b000-000000000001' limit 1) <> '00000000-0000-4000-a000-00000000000b' then
    raise exception 'FAIL: by defaults to caller'; end if;
end $$;
do $$ declare ok boolean := false; begin
  begin
    insert into public.reach_followups (person_id, by, kind) values
      ('00000000-0000-4000-b000-000000000001', '00000000-0000-4000-a000-00000000000a', 'call');
  exception when others then ok := true; end;
  if not ok then raise exception 'FAIL: team cannot log as someone else'; end if;
end $$;
do $$ declare ok boolean := false; begin
  begin
    insert into public.reach_people (e164, name) values ('+264811111111', 'Dup');
  exception when unique_violation then ok := true; end;
  if not ok then raise exception 'FAIL: e164 unique'; end if;
end $$;
delete from public.reach_people where id = '00000000-0000-4000-b000-000000000001';
do $$ begin if (select count(*) from public.reach_people) = 0 then raise exception 'FAIL: team cannot delete people'; end if; end $$;
do $$ declare ok boolean := false; begin
  begin
    insert into public.follow_up_team (user_id) values ('00000000-0000-4000-a000-00000000000c');
  exception when others then ok := true; end;
  if not ok then raise exception 'FAIL: team cannot add team members'; end if;
end $$;
do $$ declare ok boolean := false; begin
  begin
    insert into public.reach_wa_jobs (total) values (1);
  exception when others then ok := true; end;
  if not ok then raise exception 'FAIL: no client writes to wa jobs'; end if;
end $$;
do $$ declare me json := public.reach_me(); begin
  if (me->>'on_team')::boolean is not true or (me->>'is_admin')::boolean is not false then
    raise exception 'FAIL: reach_me for team %', me; end if;
end $$;
do $$ begin
  if (select count(*) from public.profiles where id = '00000000-0000-4000-a000-00000000000a') <> 1 then
    raise exception 'FAIL: team can read profiles names'; end if;
end $$;
reset role;

-- Outsider sees nothing, writes nothing
select pg_temp.act_as('00000000-0000-4000-a000-00000000000c');
do $$ begin
  if (select count(*) from public.reach_people) <> 0 or (select count(*) from public.reach_followups) <> 0 then
    raise exception 'FAIL: outsider sees nothing'; end if;
end $$;
do $$ declare ok boolean := false; begin
  begin
    insert into public.reach_people (e164, name) values ('+264812222222', 'X');
  exception when others then ok := true; end;
  if not ok then raise exception 'FAIL: outsider cannot add people'; end if;
end $$;
do $$ declare me json := public.reach_me(); begin
  if (me->>'on_team')::boolean is not false then raise exception 'FAIL: reach_me outsider %', me; end if;
end $$;
reset role;

-- Admin
select pg_temp.act_as('00000000-0000-4000-a000-00000000000a');
insert into public.follow_up_team (user_id, added_by)
  values ('00000000-0000-4000-a000-00000000000c', '00000000-0000-4000-a000-00000000000a');
delete from public.follow_up_team where user_id = '00000000-0000-4000-a000-00000000000c';
delete from public.reach_people where id = '00000000-0000-4000-b000-000000000001';
do $$ begin if (select count(*) from public.reach_people where id = '00000000-0000-4000-b000-000000000001') <> 0 then raise exception 'FAIL: admin deletes people'; end if; end $$;
do $$ declare me json := public.reach_me(); begin
  if (me->>'is_admin')::boolean is not true then raise exception 'FAIL: reach_me admin %', me; end if;
end $$;
reset role;

select 'ALL PASS' as result;
