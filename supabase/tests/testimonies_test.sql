-- Testimonies: staff post, everyone reads published ones, signed-in members
-- react once each. Run with
-- `node tool/supabase_sql.mjs --rollback supabase/tests/testimonies_test.sql`;
-- every row it makes is rolled back. Each check fails with its own label.

insert into auth.users (id, email, raw_user_meta_data, aud, role)
values ('00000000-0000-4000-a000-00000000000a', 'testimony-test-a@example.test', '{"display_name":"Testimony Test A"}', 'authenticated', 'authenticated'),
       ('00000000-0000-4000-a000-00000000000b', 'testimony-test-b@example.test', '{"display_name":"Testimony Test B"}', 'authenticated', 'authenticated'),
       ('00000000-0000-4000-a000-00000000000c', 'testimony-test-p@example.test', '{"display_name":"Testimony Test P"}', 'authenticated', 'authenticated');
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

-- Staff P posts one published testimony and one draft
select pg_temp.as_user('00000000-0000-4000-a000-00000000000c');
with r as (
  insert into public.testimonies (user_id, title, description, image_url, is_published)
  values ('00000000-0000-4000-a000-00000000000a', 'Healed after 11 years', 'God healed my stomach.', 'https://example.test/t1.jpg', true) returning id)
insert into ids select 'published', id from r;
with r as (
  insert into public.testimonies (title, description) values ('Draft story', 'Not yet.') returning id)
insert into ids select 'draft', id from r;
do $$ begin
  begin
    insert into public.testimonies (title, description) values ('   ', 'x');
    raise exception 'a title is required';
  exception when check_violation then null; end;
end $$;

-- Signed out
select pg_temp.as_anon();
do $$ begin
  assert (select count(*) from public.testimonies where id in (select id from ids)) = 1, 'signed out sees only published testimonies';
  assert (select hearts from public.testimony_reaction_counts(array[(select id from ids where name = 'published')])) = 0, 'counts work signed out';
end $$;

-- Member A
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
insert into public.testimony_reactions (testimony_id, user_id, kind)
values ((select id from ids where name = 'published'), '00000000-0000-4000-a000-00000000000a', 'heart');
do $$ begin
  begin
    insert into public.testimonies (title, description) values ('Mine', 'x');
    raise exception 'members cannot post testimonies';
  exception when insufficient_privilege then null; end;
  begin
    insert into public.testimony_reactions (testimony_id, user_id, kind)
    values ((select id from ids where name = 'draft'), '00000000-0000-4000-a000-00000000000a', 'heart');
    raise exception 'no reaction on a draft';
  exception when insufficient_privilege then null; end;
  begin
    insert into public.testimony_reactions (testimony_id, user_id, kind)
    values ((select id from ids where name = 'published'), '00000000-0000-4000-a000-00000000000b', 'heart');
    raise exception 'cannot react for someone else';
  exception when insufficient_privilege then null; end;
  begin
    insert into public.testimony_reactions (testimony_id, user_id, kind)
    values ((select id from ids where name = 'published'), '00000000-0000-4000-a000-00000000000a', 'thumbs_up');
    raise exception 'one reaction per member';
  exception when unique_violation then null; end;
  begin
    update public.testimony_reactions set kind = 'clap' where user_id = '00000000-0000-4000-a000-00000000000a';
    raise exception 'only heart or thumbs up';
  exception when check_violation then null; end;
  update public.testimony_reactions set kind = 'thumbs_up' where user_id = '00000000-0000-4000-a000-00000000000a';
end $$;

-- Member B
select pg_temp.as_user('00000000-0000-4000-a000-00000000000b');
insert into public.testimony_reactions (testimony_id, user_id, kind)
values ((select id from ids where name = 'published'), '00000000-0000-4000-a000-00000000000b', 'heart');
do $$ declare h int; t int; mine text; begin
  select hearts, thumbs, my_reaction into h, t, mine
  from public.testimony_reaction_counts(array[(select id from ids where name = 'published')]);
  assert h = 1 and t = 1, 'counts hearts and thumbs';
  assert mine = 'heart', 'my reaction is mine';
  assert (select count(*) from public.testimony_reactions) = 1, 'members see only their own reactions';
  assert (select count(*) from public.profiles where id = '00000000-0000-4000-a000-00000000000a') = 0, 'no profile leak through testimonies';
  assert not exists (select 1 from public.testimony_reaction_counts(array[(select id from ids where name = 'draft')])), 'no counts for drafts';
end $$;

-- Member A takes the reaction back
select pg_temp.as_user('00000000-0000-4000-a000-00000000000a');
delete from public.testimony_reactions where user_id = '00000000-0000-4000-a000-00000000000a';
do $$ begin
  assert (select thumbs from public.testimony_reaction_counts(array[(select id from ids where name = 'published')])) = 0, 'taking a reaction back';
end $$;

-- Staff P
select pg_temp.as_user('00000000-0000-4000-a000-00000000000c');
do $$ begin
  assert (select count(*) from public.testimonies where id in (select id from ids)) = 2, 'admin sees drafts';
  assert (select count(*) from public.testimony_reactions where testimony_id = (select id from ids where name = 'published')) = 1, 'admin sees every reaction';
end $$;

reset role;
select 'all testimony checks passed' as result;
