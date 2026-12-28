-- Academy resources: files and links attached to a Bible Study course
-- (lesson_id null = whole course) or to one day. Read by the Prayer Watch
-- app; managed from the desktop admin. Visibility follows the parent
-- course's is_published flag, like bible_study_lessons (00045).
-- Audio/video rows keep the media server file URL in url and its item id
-- in media_id; PDFs keep their storage object path in storage_path.
create table public.bible_study_resources (
  id           uuid primary key default gen_random_uuid(),
  course_id    uuid not null references public.bible_study_courses (id) on delete cascade,
  lesson_id    uuid references public.bible_study_lessons (id) on delete cascade,
  kind         text not null check (kind in ('pdf', 'audio', 'video', 'link')),
  title        text not null check (char_length(trim(title)) between 1 and 150),
  url          text not null check (url like 'https://%'),
  media_id     uuid,
  storage_path text,
  sort_order   integer not null default 0,
  created_at   timestamptz not null default now()
);
create index bible_study_resources_course_idx on public.bible_study_resources (course_id, sort_order);

alter table public.bible_study_resources enable row level security;
create policy "bible_study_resources_select_published_course" on public.bible_study_resources
  for select to authenticated using (
    exists (
      select 1 from public.bible_study_courses c
      where c.id = bible_study_resources.course_id and c.is_published
    )
  );
create policy "bible_study_resources_admin_all" on public.bible_study_resources
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- PDFs only, 20 MB. Public read so the app can open the file URL directly.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('course-resources', 'course-resources', true, 20971520, array['application/pdf'])
on conflict (id) do nothing;

create policy "course_resources_select_public" on storage.objects
  for select using (bucket_id = 'course-resources');
create policy "course_resources_admin_insert" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'course-resources' and public.is_admin(auth.uid()));
create policy "course_resources_admin_delete" on storage.objects
  for delete to authenticated
  using (bucket_id = 'course-resources' and public.is_admin(auth.uid()));
