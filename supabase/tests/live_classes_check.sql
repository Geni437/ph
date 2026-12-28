-- Run with: node tool/supabase_sql.mjs --rollback supabase/tests/live_classes_check.sql
-- (after 00096 is applied). Raises on any failure; prints nothing else.
do $$
declare
  c uuid; l uuid; other uuid; k uuid;
begin
  insert into public.bible_study_courses (title, is_published) values ('check course', true) returning id into c;
  insert into public.bible_study_lessons (course_id, title, body, sort_order) values (c, 'd1', 'b', 0) returning id into l;
  insert into public.bible_study_courses (title, is_published) values ('other', true) returning id into other;
  insert into public.bible_study_live_classes (course_id, lesson_id, title, starts_at)
    values (c, l, 'Class', now() + interval '1 day') returning id into k;
  if (select status from public.bible_study_live_classes where id = k) <> 'scheduled' then
    raise exception 'default status';
  end if;
  begin
    insert into public.bible_study_live_classes (course_id, lesson_id, title, starts_at)
      values (other, l, 'Wrong course', now());
    raise exception 'day from another course was accepted';
  exception when raise_exception then
    if sqlerrm not like '%must belong%' then raise; end if;
  end;
  begin
    update public.bible_study_live_classes set status = 'paused' where id = k;
    raise exception 'bad status accepted';
  exception when check_violation then null;
  end;
  if exists (select 1 from pg_policies where policyname = 'course_resources_select_public') then
    raise exception 'course_resources_select_public still there';
  end if;
  if (select count(*) from pg_policies where tablename = 'bible_study_live_classes') <> 2 then
    raise exception 'expected 2 policies';
  end if;
  raise notice 'live_classes_check ok';
end $$;
select 'live_classes_check ok';
