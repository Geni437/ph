-- Tests for 00091_reach_registrations. Run inside a rolled-back transaction
-- (with the migration first while it isn't live yet):
--   node tool/supabase_sql.mjs --rollback <00091 + this file>
-- 1. reach_register adds a visitor once, never duplicates a number.
-- 2. reach_register adds or updates a partner with the pledge.
-- 3. Only team editors may call it (not viewers); texts_off likewise; config for members.

insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('00000000-0000-4000-a091-0000000000a1', 'rg-team@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Team RG"}'),
  ('00000000-0000-4000-a091-0000000000a2', 'rg-out@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Outsider RG"}'),
  ('00000000-0000-4000-a091-0000000000a3', 'rg-view@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Viewer RG"}');
insert into public.follow_up_team (user_id) values ('00000000-0000-4000-a091-0000000000a1');
insert into public.follow_up_team (user_id, role) values ('00000000-0000-4000-a091-0000000000a3', 'viewer');
insert into public.reach_people (e164, name, created_by) values ('+264817770001', 'Known Person', null);
insert into public.reach_config (key, value) values ('api_token', 'tok-test')
  on conflict (key) do update set value = excluded.value;

create or replace function pg_temp.act_as(uid uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end $$;

-- Partners are admin-only under RLS, so checks read them as the owner.
create or replace function pg_temp.as_owner() returns void language plpgsql as $$
begin
  execute 'reset role';
end $$;

select pg_temp.act_as('00000000-0000-4000-a091-0000000000a1');

do $$ declare r text; n int; begin
  -- register visitor adds person
  r := public.reach_register('11111111-0000-4000-a091-000000000001', 'visitor', 'Anna Demo', '+264817770002',
         1, 2, null, null, null, false);
  if r <> 'added' then raise exception 'FAIL: register visitor adds person (%)', r; end if;
  -- register twice keeps one person
  r := public.reach_register('11111111-0000-4000-a091-000000000001', 'visitor', 'Anna Demo', '+264817770002',
         null, null, null, null, null, false);
  select count(*) into n from public.reach_people where e164 = '+264817770002';
  if r <> 'existing' or n <> 1 then raise exception 'FAIL: register twice keeps one person (%, %)', r, n; end if;
  -- existing number is not duplicated
  r := public.reach_register('11111111-0000-4000-a091-000000000002', 'visitor', 'Someone', '+264817770001',
         null, null, null, null, null, false);
  select count(*) into n from public.reach_people where e164 = '+264817770001';
  if r <> 'existing' or n <> 1 then raise exception 'FAIL: existing number is not duplicated (%, %)', r, n; end if;
  if (select name from public.reach_people where e164 = '+264817770001') <> 'Known Person' then
    raise exception 'FAIL: existing person keeps their name'; end if;
end $$;

do $$ declare r text; p record; begin
  -- register partner adds pledge
  r := public.reach_register('11111111-0000-4000-a091-000000000003', 'partner', 'Daniel Demo', '+264817770003',
         5, 6, 'monthly', 30000, 25, true);
  perform pg_temp.as_owner();
  select * into strict p from public.reach_partners where e164 = '+264817770003';
  if r <> 'added' or p.pledge_cents <> 30000 or p.pledge_day <> 25 or not p.texts_ok or not p.pledge_monthly
     or p.how <> 'QR registration' or p.birth_month <> 5 then
    raise exception 'FAIL: register partner adds pledge (%)', r; end if;
  perform pg_temp.act_as('00000000-0000-4000-a091-0000000000a1');
  -- partner again updates pledge
  r := public.reach_register('11111111-0000-4000-a091-000000000004', 'partner', 'Daniel Demo', '+264817770003',
         null, null, 'once', 50000, null, false);
  perform pg_temp.as_owner();
  select * into strict p from public.reach_partners where e164 = '+264817770003';
  if r <> 'updated' or p.pledge_cents <> 50000 or p.pledge_monthly or p.pledge_day is not null
     or p.birth_month <> 5 then
    raise exception 'FAIL: partner again updates pledge (%)', r; end if;
  -- registering again without a pledge keeps it, and never reactivates
  update public.reach_partners set active = false where e164 = '+264817770003';
  perform pg_temp.act_as('00000000-0000-4000-a091-0000000000a1');
  r := public.reach_register('11111111-0000-4000-a091-000000000007', 'partner', 'Daniel Demo', '+264817770003',
         null, null, 'monthly', null, null, true);
  perform pg_temp.as_owner();
  select * into strict p from public.reach_partners where e164 = '+264817770003';
  if r <> 'updated' or p.pledge_cents <> 50000 or p.pledge_monthly or p.texts_ok or p.active then
    raise exception 'FAIL: no pledge keeps the pledge and stays inactive (%, %, %, %)', p.pledge_cents, p.pledge_monthly, p.texts_ok, p.active; end if;
  perform pg_temp.act_as('00000000-0000-4000-a091-0000000000a1');
end $$;

do $$ begin
  -- texts off clears texts_ok
  perform public.reach_register('11111111-0000-4000-a091-000000000005', 'partner', 'Texter', '+264817770004',
         null, null, 'monthly', 10000, 1, true);
  perform public.reach_texts_off('+264817770004');
  perform pg_temp.as_owner();
  if (select texts_ok from public.reach_partners where e164 = '+264817770004') is distinct from false then
    raise exception 'FAIL: texts off clears texts_ok'; end if;
  perform pg_temp.act_as('00000000-0000-4000-a091-0000000000a1');
  -- config readable by members
  if (public.reach_api_config() ->> 'token') <> 'tok-test'
     or (public.reach_api_config() ->> 'base') <> 'https://media-api.kingdomplatformchurch.site' then
    raise exception 'FAIL: config readable by members'; end if;
end $$;

-- The table itself stays closed, even to members.
do $$ begin
  begin
    perform 1 from public.reach_config;
    raise exception 'FAIL: reach_config table is closed';
  exception when insufficient_privilege then null;
  end;
end $$;

select pg_temp.act_as('00000000-0000-4000-a091-0000000000a3');
do $$ begin
  begin
    perform public.reach_register('11111111-0000-4000-a091-000000000008', 'partner', 'X', '+264817770003',
      null, null, 'monthly', 100, 1, true);
    raise exception 'FAIL: viewer is refused';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.reach_texts_off('+264817770004');
    raise exception 'FAIL: texts off refused to viewers';
  exception when insufficient_privilege then null;
  end;
end $$;

select pg_temp.act_as('00000000-0000-4000-a091-0000000000a2');
do $$ begin
  begin
    perform public.reach_register('11111111-0000-4000-a091-000000000006', 'visitor', 'X', '+264817770005',
      null, null, null, null, null, false);
    raise exception 'FAIL: non-member is refused';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.reach_api_config();
    raise exception 'FAIL: config refused to non-members';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.reach_texts_off('+264817770004');
    raise exception 'FAIL: texts off refused to non-members';
  exception when insufficient_privilege then null;
  end;
end $$;

select 'all 00091 tests passed' as result;
