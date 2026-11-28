-- Verse-level highlights, shared by both Bible Study's Scripture step and
-- the standalone Bible reader — keyed by normalized book/chapter/verse
-- (not the raw citation string) so a verse highlighted from either place
-- resolves to the same row. Tapping the same color again removes the
-- highlight; a different color replaces it (last write wins, no history).
create table public.verse_highlights (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  book        text not null,
  chapter     integer not null,
  verse       integer not null,
  color       text not null,
  created_at  timestamptz not null default now(),
  unique (user_id, book, chapter, verse)
);

create index verse_highlights_user_book_chapter_idx
  on public.verse_highlights (user_id, book, chapter);
