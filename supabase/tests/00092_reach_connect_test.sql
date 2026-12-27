-- Tests for 00092_reach_connect. Run inside a rolled-back transaction
-- (with the migration first while it isn't live yet):
--   node tool/supabase_sql.mjs --rollback <00092 + this file>
-- Permissions, devices, pastoral care, gift receipts and Birthday Blessing.

insert into auth.users (id, email, aud, role, raw_user_meta_data) values
  ('00000000-0000-4000-a092-0000000000a1', 'cn-admin@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Admin CN"}'),
  ('00000000-0000-4000-a092-0000000000a2', 'cn-member@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Member CN"}'),
  ('00000000-0000-4000-a092-0000000000a3', 'cn-finance@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Finance CN"}'),
  ('00000000-0000-4000-a092-0000000000a4', 'cn-care@test.invalid', 'authenticated', 'authenticated', '{"display_name":"Care CN"}');
update public.profiles set role = 'admin' where id = '00000000-0000-4000-a092-0000000000a1';
insert into public.follow_up_team (user_id) values
  ('00000000-0000-4000-a092-0000000000a2'),
  ('00000000-0000-4000-a092-0000000000a3'),
  ('00000000-0000-4000-a092-0000000000a4');
insert into public.reach_partners (id, name, e164, pledge_cents, pledge_day)
  values ('22222222-0000-4000-a092-000000000001', 'Daniel Demo', '+264818880001', 30000, 25);
insert into public.prayer_requests (id, user_id, message)
  values ('33333333-0000-4000-a092-000000000001', '00000000-0000-4000-a092-0000000000a2', 'Please pray for my mother.');

create or replace function pg_temp.act_as(uid uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end $$;
create or replace function pg_temp.as_owner() returns void language plpgsql as $$
begin
  execute 'reset role';
end $$;

-- ------------------------------------------------------------ permissions
select pg_temp.act_as('00000000-0000-4000-a092-0000000000a2');
do $$ declare n int; me json; ok boolean := false; begin
  select count(*) into n from public.reach_partners;
  if n <> 0 then raise exception 'FAIL: member without finance cannot read partners (%)', n; end if;
  me := public.reach_me();
  if (me->>'can_finance')::boolean or (me->>'can_export')::boolean or (me->>'can_care')::boolean then
    raise exception 'FAIL: member flags default off (%)', me;
  end if;
  begin
    perform public.reach_set_permissions('00000000-0000-4000-a092-0000000000a3', true, false, false);
  exception when insufficient_privilege then ok := true;
  end;
  if not ok then raise exception 'FAIL: set permissions admin only'; end if;
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a1');
do $$ declare me json; begin
  me := public.reach_me();
  if not ((me->>'can_finance')::boolean and (me->>'can_export')::boolean and (me->>'can_care')::boolean) then
    raise exception 'FAIL: admin has every permission (%)', me;
  end if;
  perform public.reach_set_permissions('00000000-0000-4000-a092-0000000000a3', true, true, false);
  perform public.reach_set_permissions('00000000-0000-4000-a092-0000000000a4', false, false, true);
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a3');
do $$ declare n int; me json; begin
  select count(*) into n from public.reach_partners where id = '22222222-0000-4000-a092-000000000001';
  if n <> 1 then raise exception 'FAIL: finance member can read partners'; end if;
  me := public.reach_me();
  if not (me->>'can_finance')::boolean or not (me->>'can_export')::boolean or (me->>'can_care')::boolean then
    raise exception 'FAIL: reach_me returns the flags (%)', me;
  end if;
end $$;

-- ------------------------------------------------------------ gifts and receipts
do $$ declare g uuid; r text; r2 text; begin
  insert into public.reach_partner_gifts (partner_id, given_on, kind, amount_cents)
    values ('22222222-0000-4000-a092-000000000001', '2026-12-20', 'money', 30000) returning id, receipt_no into g, r;
  if r is null or r !~ '^2026-[0-9]{4}$' then raise exception 'FAIL: finance gift gets a receipt number (%)', r; end if;
  insert into public.reach_partner_gifts (partner_id, given_on, kind, amount_cents)
    values ('22222222-0000-4000-a092-000000000001', '2026-12-21', 'money', 10000) returning receipt_no into r2;
  if r2 <= r then raise exception 'FAIL: receipt numbers go up (% then %)', r, r2; end if;
end $$;

-- Someone without finance rights (e.g. a future screen) records a gift: pending.
select pg_temp.as_owner();
select set_config('request.jwt.claims', json_build_object('sub', '00000000-0000-4000-a092-0000000000a2', 'role', 'authenticated')::text, true);
do $$ declare v boolean; r text; begin
  insert into public.reach_partner_gifts (id, partner_id, given_on, kind, amount_cents)
    values ('44444444-0000-4000-a092-000000000001', '22222222-0000-4000-a092-000000000001', '2026-12-22', 'money', 5000)
    returning verified, receipt_no into v, r;
  if v or r is not null then raise exception 'FAIL: non-finance gift is pending (% %)', v, r; end if;
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a3');
do $$ declare r text; begin
  r := public.reach_gift_verify('44444444-0000-4000-a092-000000000001');
  if r !~ '^2026-[0-9]{4}$' then raise exception 'FAIL: verify assigns receipt number (%)', r; end if;
  if public.reach_gift_verify('44444444-0000-4000-a092-000000000001') <> r then
    raise exception 'FAIL: verifying twice keeps the number';
  end if;
end $$;

-- ------------------------------------------------------------ devices
select pg_temp.act_as('00000000-0000-4000-a092-0000000000a2');
do $$ declare s text; begin
  s := public.reach_device_check('install-m-1', 'Galaxy A15');
  if s <> 'approved' then raise exception 'FAIL: first device approved (%)', s; end if;
  s := public.reach_device_check('install-m-1', 'Galaxy A15');
  if s <> 'approved' then raise exception 'FAIL: same device stays approved (%)', s; end if;
  s := public.reach_device_check('install-m-2', 'Galaxy S24');
  if s <> 'pending' then raise exception 'FAIL: first device approved, second pending (%)', s; end if;
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a1');
do $$ declare d uuid; n int; list json; begin
  select count(*) into n from public.reach_alerts where user_id = '00000000-0000-4000-a092-0000000000a1' and kind = 'device';
  if n <> 1 then raise exception 'FAIL: admins are told about a new device (%)', n; end if;
  list := public.reach_devices_list();
  select (x->>'id')::uuid into d from json_array_elements(list) x where x->>'install_id' = 'install-m-2';
  if d is null or (select x->>'user_name' from json_array_elements(list) x where x->>'install_id' = 'install-m-2') <> 'Member CN' then
    raise exception 'FAIL: devices list names the person (%)', list;
  end if;
  perform public.reach_device_decide(d, true);
  select (x->>'id')::uuid into d from json_array_elements(list) x where x->>'install_id' = 'install-m-1';
  perform public.reach_device_revoke(d);
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a2');
do $$ declare ok boolean := false; begin
  if public.reach_device_check('install-m-2', 'Galaxy S24') <> 'approved' then raise exception 'FAIL: approved device'; end if;
  if public.reach_device_check('install-m-1', 'Galaxy A15') <> 'revoked' then
    raise exception 'FAIL: revoked device reports revoked';
  end if;
  begin
    perform public.reach_devices_list();
  exception when insufficient_privilege then ok := true;
  end;
  if not ok then raise exception 'FAIL: devices list is admins only'; end if;
end $$;

-- ------------------------------------------------------------ pastoral care
select pg_temp.act_as('00000000-0000-4000-a092-0000000000a2');
do $$ declare ok boolean := false; n int; begin
  begin
    perform public.reach_care_list();
  exception when insufficient_privilege then ok := true;
  end;
  if not ok then raise exception 'FAIL: care hidden without care flag'; end if;
  select count(*) into n from public.reach_care;
  if n <> 0 then raise exception 'FAIL: care table hidden without care flag'; end if;
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a4');
do $$ declare list json; one json; begin
  list := public.reach_care_list();
  select x into one from json_array_elements(list) x where x->>'id' = '33333333-0000-4000-a092-000000000001';
  if one is null or one::text like '%mother%' or (one->>'number')::int < 1 or one->>'status' <> 'awaiting' then
    raise exception 'FAIL: care list hides request text (%)', one;
  end if;
  perform public.reach_care_save('33333333-0000-4000-a092-000000000001', '00000000-0000-4000-a092-0000000000a4',
    'call', '2026-12-30', 'contacted', 'Called, will visit.');
  one := public.reach_care_get('33333333-0000-4000-a092-000000000001');
  if one->>'message' <> 'Please pray for my mother.' or one->>'status' <> 'contacted' or one->>'consent' <> 'call'
     or one->>'notes' <> 'Called, will visit.' or one->>'assigned_name' <> 'Care CN' then
    raise exception 'FAIL: care page shows text and saves fields (%)', one;
  end if;
end $$;

-- ------------------------------------------------------------ Birthday Blessing
select pg_temp.as_owner();
insert into public.reach_blessing_budget (month, budget_cents)
  values (to_char((now() at time zone 'Africa/Windhoek')::date, 'YYYY-MM'), 10000)
  on conflict (month) do update set budget_cents = excluded.budget_cents;
insert into public.reach_gift_options (id, name, price_cents, ussd, sort) values
  ('55555555-0000-4000-a092-000000000001', 'Test bundle 60', 6000, '*136#', 90),
  ('55555555-0000-4000-a092-000000000002', 'Test bundle 50', 5000, '*136#', 91);

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a2');
do $$ declare a uuid; b uuid; ok boolean := false; begin
  a := public.reach_blessing_request('+264818880011', 'Anna Demo', '55555555-0000-4000-a092-000000000001');
  begin
    b := public.reach_blessing_request('+264818880011', 'Anna Demo', '55555555-0000-4000-a092-000000000002');
  exception when unique_violation then ok := true;
  end;
  if not ok then raise exception 'FAIL: one blessing per person per year'; end if;
  ok := false;
  begin
    perform public.reach_blessing_approve(a);
  exception when insufficient_privilege then ok := true;
  end;
  if not ok then raise exception 'FAIL: approving needs finance'; end if;
  b := public.reach_blessing_request('+264818880012', 'Ben Demo', '55555555-0000-4000-a092-000000000002');
  perform public.reach_blessing_request('+264818880013', 'Cara Demo', null);
  if not exists (select 1 from json_array_elements(public.reach_blessings_year()) j
                  where j->>'e164' = '+264818880013' and j->>'status' = 'sms_only') then
    raise exception 'FAIL: SMS only costs nothing';
  end if;
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a3');
do $$ declare a uuid; b uuid; ok boolean := false; m json; begin
  select id into a from public.reach_blessings where person_e164 = '+264818880011';
  select id into b from public.reach_blessings where person_e164 = '+264818880012';
  perform public.reach_blessing_approve(a);                -- holds 6000 of 10000
  begin
    perform public.reach_blessing_approve(b);              -- 5000 more would be 11000
  exception when check_violation then ok := true;
  end;
  if not ok then raise exception 'FAIL: over budget refused'; end if;
  m := public.reach_blessing_month(to_char((now() at time zone 'Africa/Windhoek')::date, 'YYYY-MM'));
  if (m->>'holds')::int <> 6000 or (m->>'budget')::int <> 10000 then raise exception 'FAIL: month holds (%)', m; end if;
end $$;

-- The church phone operator (any editor) buys it.
select pg_temp.act_as('00000000-0000-4000-a092-0000000000a2');
do $$ declare a uuid; ok boolean := false; list json; begin
  list := public.reach_blessings_for_purchase();
  if json_array_length(list) <> 1 or list->0->>'ussd' <> '*136#' then raise exception 'FAIL: purchase list (%)', list; end if;
  a := (list->0->>'id')::uuid;
  begin
    perform public.reach_blessing_confirm(a, 6500, 'REF1');
  exception when check_violation then ok := true;
  end;
  if not ok then raise exception 'FAIL: cost above limit refused'; end if;
  perform public.reach_blessing_confirm(a, 4500, 'MTC-123');
  if not public.reach_blessing_sms_sent(a) then raise exception 'FAIL: gift sms marked once'; end if;
  if public.reach_blessing_sms_sent(a) then raise exception 'FAIL: gift sms only once'; end if;
  -- The church server couldn't take it: undo, so the text can go later.
  perform public.reach_blessing_sms_unsent(a);
  if not public.reach_blessing_sms_sent(a) then raise exception 'FAIL: gift sms can go again after undo'; end if;
end $$;

select pg_temp.act_as('00000000-0000-4000-a092-0000000000a3');
do $$ declare m json; b uuid; begin
  m := public.reach_blessing_month(to_char((now() at time zone 'Africa/Windhoek')::date, 'YYYY-MM'));
  if (m->>'spent')::int <> 4500 or (m->>'holds')::int <> 0 then raise exception 'FAIL: confirm releases difference (%)', m; end if;
  select id into b from public.reach_blessings where person_e164 = '+264818880012';
  perform public.reach_blessing_approve(b);                -- 4500 + 5000 fits in 10000 now
end $$;

-- Approved last month, not bought yet: it still holds money now.
select pg_temp.as_owner();
update public.reach_blessings set approved_at = now() - interval '40 days' where person_e164 = '+264818880012';
select pg_temp.act_as('00000000-0000-4000-a092-0000000000a3');
do $$ declare m json; begin
  m := public.reach_blessing_month(to_char((now() at time zone 'Africa/Windhoek')::date, 'YYYY-MM'));
  if (m->>'holds')::int <> 5000 then raise exception 'FAIL: older approval still holds (%)', m; end if;
end $$;
-- Unsure whether it went through: the money may be gone, so it still counts.
select pg_temp.as_owner();
update public.reach_blessings set status = 'review' where person_e164 = '+264818880012';
select pg_temp.act_as('00000000-0000-4000-a092-0000000000a3');
do $$ declare m json; begin
  m := public.reach_blessing_month(to_char((now() at time zone 'Africa/Windhoek')::date, 'YYYY-MM'));
  if (m->>'holds')::int <> 5000 then raise exception 'FAIL: review gift still holds (%)', m; end if;
end $$;

select 'all 00092 tests passed' as result;
