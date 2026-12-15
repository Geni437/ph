-- Sections for the TV playlist (Sermons, Testimonies, ...). Every video in a
-- section is a 'tv_filler' item; together, in section order and then in their
-- own order, they fill every minute no clock-time programme is using, looping.
create table if not exists tv_sections (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  sort_order integer not null,
  created_at timestamptz not null default now()
);

alter table media_items add column if not exists section_id uuid references tv_sections(id) on delete restrict;
create index if not exists media_items_section_id_idx on media_items (section_id);

insert into tv_sections (name, sort_order)
select name, ord from (values ('Sermons', 1), ('Testimonies', 2), ('Worship', 3), ('Teachings', 4), ('Announcements', 5)) v(name, ord)
where not exists (select 1 from tv_sections);

-- The filler that looped before sections existed keeps playing, as announcements.
update media_items set section_id = (select id from tv_sections where name = 'Announcements' order by sort_order limit 1)
where content_type = 'tv_filler' and section_id is null;
