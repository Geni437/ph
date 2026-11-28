-- verse_highlights: personal data, owner-only. Same shape as
-- sermon_bookmarks — no admin override needed, this isn't curated content.
alter table public.verse_highlights enable row level security;

create policy "verse_highlights_owner_all" on public.verse_highlights
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
