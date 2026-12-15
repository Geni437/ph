-- Prayer requests: who can ask, see, answer, withdraw and pray. Run with
-- `node tool/supabase_sql.mjs --rollback supabase/tests/prayer_requests_test.sql`;
-- every row it makes is rolled back. Each check fails with its own label.

-- Three accounts: members A and B, and pastor P (admin).
insert into auth.users (id, email, raw_user_meta_data, aud, role)
values ('00000000-0000-4000-a000-00000000000a', 'prayer-test-a@example.test', '{"display_name":"Prayer Test A"}', 'authenticated', 'authenticated'),
       ('00000000-0000-4000-a000-00000000000b', 'prayer-test-b@example.test', '{"display_name":"Prayer Test B"}', 'authenticated', 'authenticated'),
       ('00000000-0000-4000-a000-00000000000c', 'prayer-test-p@example.test', '{"display_name":"Prayer Test P"}', 'authenticated', 'authenticated');
update public.profiles set role = 'admin' where id = '00000000-0000-4000-a000-00000000000c';

create temporary table ids (name text primary key, id uuid);
grant all on ids to authenticated, anon;

create function pg_temp.as_user(uid text) returns void language plpgsql as $$
begin
  perform set_config('role', 'authenticated', true);
  perform set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
end $$;
create function pg_temp.as_anon() returns void language plpgsql as $$
begin
  perform set_config('role', 'anon', true);
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
end $$;

-- As member A
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
with r as (
  insert into public.prayer_requests (user_id, message, is_anonymous, share_on_wall)
  values ('00000000-0000-4000-a000-00000000000a', 'Pray for my mother', true, true) returning id)
insert into ids select 'wall', id from r;
with r as (
  insert into public.prayer_requests (user_id, message, is_anonymous, share_on_wall)
  values ('00000000-0000-4000-a000-00000000000a', 'Private one', false, false) returning id)
insert into ids select 'private', id from r;
do $$ begin
  begin
    insert into public.prayer_requests (user_id, message) values ('00000000-0000-4000-a000-00000000000b', 'As B');
    raise exception 'cannot ask as someone else';
  exception when insufficient_privilege then null; end;
  begin
    insert into public.prayer_requests (user_id, message) values ('00000000-0000-4000-a000-00000000000a', '   ');
    raise exception 'blank message refused';
  exception when check_violation then null; end;
end $$;
-- A member can't date a request, or fill in the pastors' columns, to pin it on the wall.
with r as (
  insert into public.prayer_requests (user_id, message, share_on_wall, created_at, replied_by, replied_at, answered_at)
  values ('00000000-0000-4000-a000-00000000000a', 'Pinned forever?', true, '2099-01-01', '00000000-0000-4000-a000-00000000000c', now(), now())
  returning id, created_at, replied_by, replied_at, answered_at)
insert into ids select 'dated', id from r;
reset role;
do $$ declare d record; begin
  select * into d from public.prayer_requests where id = (select id from ids where name = 'dated');
  assert d.created_at <= now() + interval '1 minute', 'a member cannot set when a request was asked';
  assert d.replied_by is null and d.replied_at is null and d.answered_at is null, 'a member cannot fill in the pastors'' columns';
end $$;
delete from public.prayer_requests where id = (select id from ids where name = 'dated');
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
do $$ declare n int; begin
  update public.prayer_requests set status = 'answered' where id = (select id from ids where name = 'private');
  get diagnostics n = row_count;
  assert n = 0, 'member cannot answer';
end $$;

-- As member B
select pg_temp.as_user('00000000-0000-4000-a000-00000000000b');
do $$ declare w record; begin
  assert (select count(*) from public.prayer_requests) = 0, 'member B cannot see A''s private request';
  select * into w from public.prayer_wall() where id = (select id from ids where name = 'wall');
  assert w.id is not null, 'shared requests show on the wall';
  assert w.display_name is null, 'anonymous hides the name on the wall';
  assert not w.is_mine, 'not mine';
  assert not exists (select 1 from public.prayer_wall() where id = (select id from ids where name = 'private')), 'private requests stay off the wall';
end $$;
insert into public.prayer_request_prayers (request_id, user_id)
values ((select id from ids where name = 'wall'), '00000000-0000-4000-a000-00000000000b');
do $$ declare w record; begin
  select * into w from public.prayer_wall() where id = (select id from ids where name = 'wall');
  assert w.prayed_count = 1 and w.i_prayed, 'I prayed counts once';
  begin
    insert into public.prayer_request_prayers (request_id, user_id)
    values ((select id from ids where name = 'wall'), '00000000-0000-4000-a000-00000000000b');
    raise exception 'one prayer per member';
  exception when unique_violation then null; end;
  begin
    insert into public.prayer_request_prayers (request_id, user_id)
    values ((select id from ids where name = 'wall'), '00000000-0000-4000-a000-00000000000a');
    raise exception 'cannot pray in someone else''s name';
  exception when insufficient_privilege then null; end;
  assert (select count(*) from public.profiles where id = '00000000-0000-4000-a000-00000000000a') = 0, 'no profile leak';
end $$;

-- As pastor P
select pg_temp.as_user('00000000-0000-4000-a000-00000000000c');
do $$ begin
  assert (select count(*) from public.prayer_requests where user_id = '00000000-0000-4000-a000-00000000000a') = 2, 'pastors see every request';
  assert (select user_id from public.prayer_requests where id = (select id from ids where name = 'wall')) = '00000000-0000-4000-a000-00000000000a', 'pastors see who asked anonymously';
  assert (select prayed_count from public.prayer_request_counts(array[(select id from ids where name = 'wall')])) = 1, 'pastors see the prayed count';
end $$;
update public.prayer_requests set status = 'answered', admin_reply = 'We prayed', answered_at = now(), wall_hidden = true
where id = (select id from ids where name = 'wall');

-- Back as member A
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
do $$ declare n int; begin
  assert (select admin_reply from public.prayer_requests where id = (select id from ids where name = 'wall')) = 'We prayed', 'member reads the reply';
  assert (select prayed_count from public.prayer_request_counts(array[(select id from ids where name = 'wall')])) = 1, 'the asker sees how many prayed';
  delete from public.prayer_requests where id = (select id from ids where name = 'wall');
  get diagnostics n = row_count;
  assert n = 0, 'cannot withdraw an answered request';
  delete from public.prayer_requests where id = (select id from ids where name = 'private');
  get diagnostics n = row_count;
  assert n = 1, 'can withdraw a pending request';
  assert not exists (select 1 from public.prayer_wall() where id = (select id from ids where name = 'wall')), 'hidden posts leave the wall';
end $$;

-- As member B, counts of someone else's request stay private
select pg_temp.as_user('00000000-0000-4000-a000-00000000000b');
do $$ begin
  assert not exists (select 1 from public.prayer_request_counts(array[(select id from ids where name = 'wall')])), 'counts only for your own requests';
end $$;

-- Signed out
select pg_temp.as_anon();
do $$ begin
  begin
    perform * from public.prayer_wall();
    raise exception 'the wall needs sign-in';
  exception when insufficient_privilege then null; end;
end $$;

reset role;
select 'all prayer checks passed' as result;
