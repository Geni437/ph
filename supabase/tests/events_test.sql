-- Events: who sees events, who can answer, and what staff see. Run with
-- `node tool/supabase_sql.mjs --rollback supabase/tests/events_test.sql`;
-- every row it makes is rolled back. Each check fails with its own label.

-- Three accounts: members A and B, and staff P (admin).
insert into auth.users (id, email, raw_user_meta_data, aud, role)
values ('00000000-0000-4000-a000-00000000000a', 'events-test-a@example.test', '{"display_name":"Events Test A"}', 'authenticated', 'authenticated'),
       ('00000000-0000-4000-a000-00000000000b', 'events-test-b@example.test', '{"display_name":"Events Test B"}', 'authenticated', 'authenticated'),
       ('00000000-0000-4000-a000-00000000000c', 'events-test-p@example.test', '{"display_name":"Events Test P"}', 'authenticated', 'authenticated');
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

-- Staff P creates a published event and a draft
select pg_temp.as_user('00000000-0000-4000-a000-00000000000c');
with r as (
  insert into public.events (title, starts_at, location, address, map_url, is_published)
  values ('Youth night', now() + interval '3 days', 'Main hall', '1 Church St', 'https://maps.example/x', true) returning id)
insert into ids select 'published', id from r;
with r as (
  insert into public.events (title, starts_at) values ('Planning', now() + interval '5 days') returning id)
insert into ids select 'draft', id from r;
do $$ begin
  begin
    insert into public.events (title, starts_at, map_url) values ('Bad link', now(), 'javascript:alert(1)');
    raise exception 'map link must be a web link';
  exception when check_violation then null; end;
end $$;

-- Signed out
select pg_temp.as_anon();
do $$ begin
  assert (select count(*) from public.events where id in (select id from ids)) = 1, 'signed out sees only published events';
  assert (select going from public.event_going_counts(array[(select id from ids where name = 'published')])) = 0, 'counts work signed out';
end $$;

-- Member A
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
insert into public.event_rsvps (event_id, user_id, status, guest_count)
values ((select id from ids where name = 'published'), '00000000-0000-4000-a000-00000000000a', 'going', 3);
do $$ begin
  assert (select count(*) from public.events where id in (select id from ids)) = 1, 'members see only published events';
  begin
    insert into public.event_rsvps (event_id, user_id, status)
    values ((select id from ids where name = 'draft'), '00000000-0000-4000-a000-00000000000a', 'going');
    raise exception 'no RSVP to a draft';
  exception when insufficient_privilege then null; end;
  begin
    insert into public.event_rsvps (event_id, user_id, status)
    values ((select id from ids where name = 'published'), '00000000-0000-4000-a000-00000000000b', 'going');
    raise exception 'cannot answer for someone else';
  exception when insufficient_privilege then null; end;
  update public.event_rsvps set attended = true where user_id = '00000000-0000-4000-a000-00000000000a';
  assert not (select attended from public.event_rsvps where user_id = '00000000-0000-4000-a000-00000000000a'), 'member cannot mark attended';
  begin
    update public.event_rsvps set guest_count = 11 where user_id = '00000000-0000-4000-a000-00000000000a';
    raise exception 'at most 10 guests';
  exception when check_violation then null; end;
  begin
    update public.event_rsvps set status = 'not_going' where user_id = '00000000-0000-4000-a000-00000000000a';
    raise exception 'can''t go clears guests';
  exception when check_violation then null; end;
  update public.event_rsvps set status = 'not_going', guest_count = 0 where user_id = '00000000-0000-4000-a000-00000000000a';
end $$;

-- Member B
select pg_temp.as_user('00000000-0000-4000-a000-00000000000b');
insert into public.event_rsvps (event_id, user_id, status, guest_count)
values ((select id from ids where name = 'published'), '00000000-0000-4000-a000-00000000000b', 'going', 1);
do $$ declare g int; gs int; begin
  assert (select count(*) from public.event_rsvps) = 1, 'member sees only their own RSVP';
  select going, guests into g, gs from public.event_going_counts(array[(select id from ids where name = 'published')]);
  assert g = 1 and gs = 1, 'counts going and guests';
  assert not exists (select 1 from public.event_going_counts(array[(select id from ids where name = 'draft')])), 'no counts for drafts';
  begin
    perform * from public.admin_event_attendees((select id from ids where name = 'published'));
    raise exception 'attendees are for admins';
  exception when insufficient_privilege then null; end;
end $$;

-- Staff P
select pg_temp.as_user('00000000-0000-4000-a000-00000000000c');
do $$ begin
  assert (select count(*) from public.admin_event_attendees((select id from ids where name = 'published'))) = 2, 'admin sees every answer';
  assert (select email from public.admin_event_attendees((select id from ids where name = 'published'))
          where user_id = '00000000-0000-4000-a000-00000000000a') = 'events-test-a@example.test', 'admin sees the email';
  assert (select display_name from public.admin_event_attendees((select id from ids where name = 'published'))
          where user_id = '00000000-0000-4000-a000-00000000000b') = 'Events Test B', 'admin sees the name';
  update public.event_rsvps set attended = true where user_id = '00000000-0000-4000-a000-00000000000b';
  assert (select attended from public.event_rsvps where user_id = '00000000-0000-4000-a000-00000000000b'), 'admin marks attended';
end $$;

reset role;
select 'all event checks passed' as result;
