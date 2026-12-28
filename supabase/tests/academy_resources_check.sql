-- Academy resources (00095) check. Run with:
--   node tool/supabase_sql.mjs --rollback supabase/tests/academy_resources_check.sql
-- Everything is rolled back. Uses one existing admin and one existing member.
create temp table ar_t (k text primary key, v uuid) on commit drop;
insert into ar_t select 'admin', id from public.profiles where role = 'admin' order by created_at limit 1;
insert into ar_t select 'member', id from public.profiles where role = 'member' order by created_at limit 1;
grant select, insert on ar_t to authenticated, anon;

-- As the admin: a published and a draft course, each with resources.
select set_config('request.jwt.claims', json_build_object('sub', (select v from ar_t where k='admin'), 'role', 'authenticated')::text, true);
set local role authenticated;
do $$
declare pub uuid; dr uuid; l uuid; failed boolean;
begin
  insert into public.bible_study_courses (title, is_published) values ('Check published', true) returning id into pub;
  insert into public.bible_study_courses (title, is_published) values ('Check draft', false) returning id into dr;
  insert into public.bible_study_lessons (course_id, title, body) values (pub, 'Day 1', 'Text') returning id into l;
  insert into ar_t values ('pub', pub), ('draft', dr), ('lesson', l);
  insert into public.bible_study_resources (course_id, kind, title, url, storage_path)
    values (pub, 'pdf', 'Workbook', 'https://x.test/a.pdf', 'c/a.pdf');
  insert into public.bible_study_resources (course_id, lesson_id, kind, title, url)
    values (pub, l, 'link', 'Reading', 'https://x.test/r');
  insert into public.bible_study_resources (course_id, kind, title, url)
    values (dr, 'video', 'Draft video', 'https://x.test/v.mp4');
  failed := false;
  begin
    insert into public.bible_study_resources (course_id, kind, title, url) values (pub, 'zip', 'Bad', 'https://x.test');
  exception when check_violation then failed := true; end;
  if not failed then raise exception 'kind zip was accepted'; end if;
  failed := false;
  begin
    insert into public.bible_study_resources (course_id, kind, title, url) values (pub, 'link', repeat('a', 151), 'https://x.test');
  exception when check_violation then failed := true; end;
  if not failed then raise exception 'title of 151 chars was accepted'; end if;
  if (select count(*) from public.bible_study_resources where course_id = dr) <> 1 then
    raise exception 'admin cannot see draft resources';
  end if;
end $$;
reset role;

-- As the member: published resources only; no writes.
select set_config('request.jwt.claims', json_build_object('sub', (select v from ar_t where k='member'), 'role', 'authenticated')::text, true);
set local role authenticated;
do $$
declare n int; blocked boolean := false;
begin
  select count(*) into n from public.bible_study_resources where course_id = (select v from ar_t where k='pub');
  if n <> 2 then raise exception 'member sees % published resources, expected 2', n; end if;
  select count(*) into n from public.bible_study_resources where course_id = (select v from ar_t where k='draft');
  if n <> 0 then raise exception 'member can see draft course resources'; end if;
  begin
    insert into public.bible_study_resources (course_id, kind, title, url)
      values ((select v from ar_t where k='pub'), 'link', 'Mine', 'https://x.test');
  exception when insufficient_privilege or others then blocked := true; end;
  if not blocked then raise exception 'member could insert a resource'; end if;
end $$;
reset role;

-- Signed out: nothing.
select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;
do $$
declare n int;
begin
  begin
    select count(*) into n from public.bible_study_resources;
  exception when insufficient_privilege then n := 0; end;
  if n <> 0 then raise exception 'anon sees % resources', n; end if;
end $$;
reset role;

-- Deleting a lesson removes its resources; deleting a course removes the rest.
do $$
begin
  delete from public.bible_study_lessons where id = (select v from ar_t where k='lesson');
  if exists (select 1 from public.bible_study_resources where lesson_id = (select v from ar_t where k='lesson')) then
    raise exception 'lesson delete left resources';
  end if;
  delete from public.bible_study_courses where id = (select v from ar_t where k='pub');
  if exists (select 1 from public.bible_study_resources where course_id = (select v from ar_t where k='pub')) then
    raise exception 'course delete left resources';
  end if;
  if not exists (select 1 from storage.buckets where id = 'course-resources' and public
                 and file_size_limit = 20971520 and allowed_mime_types = array['application/pdf']) then
    raise exception 'course-resources bucket missing or wrong';
  end if;
end $$;
select 'academy_resources_check ok' as result;
