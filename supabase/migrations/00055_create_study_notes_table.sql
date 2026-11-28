-- Personal notes taken while reading a Bible Study lesson, a devotion, or
-- scripture (from either Bible Study's Scripture step or the standalone
-- Bible reader). `lesson_id` is null for a note taken purely from the
-- Bible reader; `verse` is null for a whole-devotion note rather than one
-- attached to a specific verse. `book`/`chapter`/`verse` use the same
-- normalized keying as `verse_highlights`.
create table public.study_notes (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  lesson_id   uuid references public.bible_study_lessons (id) on delete cascade,
  book        text,
  chapter     integer,
  verse       integer,
  note_text   text not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index study_notes_user_id_idx on public.study_notes (user_id);
create index study_notes_user_book_chapter_idx
  on public.study_notes (user_id, book, chapter);
