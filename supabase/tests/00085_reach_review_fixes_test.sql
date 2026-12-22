-- Tests for 00085_reach_review_fixes. Run inside a rolled-back transaction:
--   node tool/supabase_sql.mjs --rollback supabase/tests/00085_reach_review_fixes_test.sql
-- 1. The follow-up team sees only the profiles Awaken Reach needs: other team
--    members and people named on follow-ups, not every church member.
-- 2. A WhatsApp send carries a client id, so a retry can't make a second job.
-- 3. Messages stuck in 'sending' can be marked failed so a send can go on.

insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('00000000-0000-4000-a000-0000000000a1', 'rf-team1@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Team One"}'),
  ('00000000-0000-4000-a000-0000000000a2', 'rf-team2@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Team Two"}'),
  ('00000000-0000-4000-a000-0000000000a3', 'rf-named@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Named Member"}'),
  ('00000000-0000-4000-a000-0000000000a4', 'rf-other@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Other Member"}');
insert into public.follow_up_team (user_id) values
  ('00000000-0000-4000-a000-0000000000a1'),
  ('00000000-0000-4000-a000-0000000000a2');
-- A follow-up person assigned to a member who is not on the team.
insert into public.reach_people (e164, name, assigned_to, created_by)
  values ('+264818888888', 'Visitor RF', '00000000-0000-4000-a000-0000000000a3', null);

create or replace function pg_temp.act_as(uid uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end $$;

-- 1. Profile visibility
select pg_temp.act_as('00000000-0000-4000-a000-0000000000a1');
do $$ begin
  if (select count(*) from public.profiles where id = '00000000-0000-4000-a000-0000000000a1') <> 1 then
    raise exception 'FAIL: a member sees their own profile'; end if;
  if (select count(*) from public.profiles where id = '00000000-0000-4000-a000-0000000000a2') <> 1 then
    raise exception 'FAIL: the team sees each other'; end if;
  if (select count(*) from public.profiles where id = '00000000-0000-4000-a000-0000000000a3') <> 1 then
    raise exception 'FAIL: the team sees who a person is assigned to'; end if;
  if (select count(*) from public.profiles where id = '00000000-0000-4000-a000-0000000000a4') <> 0 then
    raise exception 'FAIL: the team does not see unrelated church members'; end if;
end $$;
reset role;

select pg_temp.act_as('00000000-0000-4000-a000-0000000000a4');
do $$ begin
  if (select count(*) from public.profiles where id = '00000000-0000-4000-a000-0000000000a2') <> 0 then
    raise exception 'FAIL: an outsider does not see the team'; end if;
end $$;
reset role;

-- 2. One job per client id
insert into public.reach_wa_jobs (created_by, total, client_id)
  values (null, 1, '00000000-0000-4000-d000-000000000001');
do $$ declare ok boolean := false; begin
  begin
    insert into public.reach_wa_jobs (created_by, total, client_id)
      values (null, 1, '00000000-0000-4000-d000-000000000001');
  exception when unique_violation then ok := true; end;
  if not ok then raise exception 'FAIL: client id is unique'; end if;
end $$;

-- 3. Stuck messages
insert into public.reach_wa_jobs (id, created_by, total)
  values ('00000000-0000-4000-c000-000000000085', null, 3);
insert into public.reach_wa_messages (job_id, e164, body, state, updated_at) values
  ('00000000-0000-4000-c000-000000000085', '+264811111111', 'a', 'sending', now() - interval '20 minutes'),
  ('00000000-0000-4000-c000-000000000085', '+264812222222', 'b', 'sending', now()),
  ('00000000-0000-4000-c000-000000000085', '+264813333333', 'c', 'queued', now() - interval '20 minutes');
do $$ declare n int; begin
  n := public.reach_wa_fail_stuck('00000000-0000-4000-c000-000000000085', interval '10 minutes');
  if n <> 1 then raise exception 'FAIL: one stuck message, got %', n; end if;
  if (select state || '/' || coalesce(error, '') from public.reach_wa_messages where e164 = '+264811111111')
     <> 'failed/Not sure it sent' then raise exception 'FAIL: stuck message is failed, not sure it sent'; end if;
  if (select state from public.reach_wa_messages where e164 = '+264812222222') <> 'sending' then
    raise exception 'FAIL: a message sending right now is left alone'; end if;
  if (select state from public.reach_wa_messages where e164 = '+264813333333') <> 'queued' then
    raise exception 'FAIL: queued messages are left alone'; end if;
end $$;

do $$ begin
  if has_function_privilege('authenticated', 'public.reach_wa_fail_stuck(uuid, interval)', 'execute') then
    raise exception 'FAIL: members cannot mark messages failed'; end if;
  if not has_function_privilege('service_role', 'public.reach_wa_fail_stuck(uuid, interval)', 'execute') then
    raise exception 'FAIL: the service role can'; end if;
end $$;

select 'ALL PASS';
