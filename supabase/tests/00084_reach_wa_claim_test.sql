-- Tests for 00084_reach_wa_claim. Run inside a rolled-back transaction:
--   node tool/supabase_sql.mjs --rollback supabase/tests/00084_reach_wa_claim_test.sql
-- Two claims on a 2-item job get different messages; a third gets none, so
-- overlapping send runs never send one message twice.

insert into public.reach_wa_jobs (id, created_by, total)
  values ('00000000-0000-4000-c000-000000000001', null, 2);
insert into public.reach_wa_messages (job_id, e164, body) values
  ('00000000-0000-4000-c000-000000000001', '+264811111111', 'a'),
  ('00000000-0000-4000-c000-000000000001', '+264812222222', 'b');

create temp table claims(n int, id bigint, state text);
insert into claims select 1, id, state from public.reach_wa_claim('00000000-0000-4000-c000-000000000001');
insert into claims select 2, id, state from public.reach_wa_claim('00000000-0000-4000-c000-000000000001');
insert into claims select 3, id, state from public.reach_wa_claim('00000000-0000-4000-c000-000000000001');

do $$ begin
  if (select count(*) from claims where n = 1) <> 1 then raise exception 'FAIL: first claim gets one'; end if;
  if (select count(*) from claims where n = 2) <> 1 then raise exception 'FAIL: second claim gets one'; end if;
  if (select count(*) from claims where n = 3) <> 0 then raise exception 'FAIL: third claim gets none'; end if;
  if (select count(distinct id) from claims) <> 2 then raise exception 'FAIL: claims differ'; end if;
  if exists (select 1 from claims where state <> 'sending') then raise exception 'FAIL: claimed rows are sending'; end if;
  if (select min(id) from claims where n = 1) > (select min(id) from claims where n = 2) then
    raise exception 'FAIL: claims go in order'; end if;
end $$;

-- Signed-in members can't call it; only the service role.
do $$ begin
  if has_function_privilege('authenticated', 'public.reach_wa_claim(uuid)', 'execute') then
    raise exception 'FAIL: authenticated cannot claim'; end if;
  if has_function_privilege('anon', 'public.reach_wa_claim(uuid)', 'execute') then
    raise exception 'FAIL: anon cannot claim'; end if;
  if not has_function_privilege('service_role', 'public.reach_wa_claim(uuid)', 'execute') then
    raise exception 'FAIL: service role can claim'; end if;
end $$;

select 'ALL PASS';
