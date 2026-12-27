-- Prayer Watch (00093) check. Run with:
--   node tool/supabase_sql.mjs --rollback supabase/tests/prayer_watch_check.sql
-- Everything is rolled back. Uses one existing admin and one existing member.
create temp table pw_t (k text primary key, v uuid) on commit drop;
insert into pw_t select 'admin', id from public.profiles where role = 'admin' order by created_at limit 1;
insert into pw_t select 'member', id from public.profiles where role = 'member' order by created_at limit 1;
grant select, insert on pw_t to authenticated;

-- As the admin: create a 36-hour watch and generate hourly slots.
select set_config('request.jwt.claims', json_build_object('sub', (select v from pw_t where k='admin'), 'role', 'authenticated')::text, true);
set local role authenticated;
do $$
declare w uuid; n int; failed boolean := false;
begin
  insert into public.pw_watches (title, focus, starts_at, ends_at, slot_minutes, created_by)
  values ('Check watch', 'our city', '2031-01-03 18:00+02', '2031-01-05 06:00+02', 60, auth.uid())
  returning id into w;
  insert into pw_t values ('watch', w);
  n := public.pw_generate_slots(w);
  if n <> 36 then raise exception 'expected 36 slots, got %', n; end if;
  update public.pw_slots set member_id = (select v from pw_t where k='member')
    where watch_id = w and starts_at = '2031-01-05 05:00+02';
  update public.pw_watches set ends_at = '2031-01-05 05:00+02' where id = w;
  begin
    perform public.pw_generate_slots(w);
  exception when others then
    if sqlerrm not like '%assigned slots would be removed%' then raise; end if;
    failed := true;
  end;
  if not failed then raise exception 'shortening over an assigned slot did not raise'; end if;
  n := public.pw_generate_slots(w, true);
  if n <> 35 then raise exception 'expected 35 slots after confirm, got %', n; end if;
  -- a re-run with nothing changed keeps the same slots
  if public.pw_generate_slots(w) <> 35 then raise exception 'not idempotent'; end if;
  update public.pw_slots set member_id = (select v from pw_t where k='member')
    where watch_id = w and starts_at = '2031-01-04 02:00+02';
end $$;
reset role;

-- As the member: the draft is invisible, slots are not writable.
select set_config('request.jwt.claims', json_build_object('sub', (select v from pw_t where k='member'), 'role', 'authenticated')::text, true);
set local role authenticated;
do $$
declare n int; blocked boolean := false;
begin
  select count(*) into n from public.pw_watches where id = (select v from pw_t where k='watch');
  if n <> 0 then raise exception 'member can see a draft watch'; end if;
  begin
    insert into public.pw_slots (watch_id, starts_at, ends_at)
    values ((select v from pw_t where k='watch'), '2031-01-06 00:00+02', '2031-01-06 01:00+02');
  exception when insufficient_privilege or check_violation or others then blocked := true;
  end;
  if not blocked then raise exception 'member inserted a slot'; end if;
end $$;
reset role;

-- Publish, then the member sees it, writes points on their own slot only,
-- and can read the names of other assigned members.
update public.pw_watches set status = 'published' where id = (select v from pw_t where k='watch');
set local role authenticated;
do $$
declare n int; mine uuid; other uuid; blocked boolean := false;
begin
  select count(*) into n from public.pw_slots where watch_id = (select v from pw_t where k='watch');
  if n <> 35 then raise exception 'member sees % slots, expected 35', n; end if;
  select id into mine from public.pw_slots where watch_id = (select v from pw_t where k='watch') and member_id = auth.uid() limit 1;
  insert into public.pw_prayer_points (slot_id, position, body) values (mine, 0, 'Peace in homes across the city');
  select id into other from public.pw_slots where watch_id = (select v from pw_t where k='watch') and member_id is null limit 1;
  begin
    insert into public.pw_prayer_points (slot_id, position, body) values (other, 0, 'Not mine');
  exception when others then blocked := true;
  end;
  if not blocked then raise exception 'member wrote points on someone else''s slot'; end if;
  select count(*) into n from public.profiles p join public.pw_slots s on s.member_id = p.id
    where s.watch_id = (select v from pw_t where k='watch');
  if n < 1 then raise exception 'assigned member names are not readable'; end if;
end $$;
reset role;
select 'prayer watch check passed' as result;
