-- study_notes: personal data, owner-only. Same shape as sermon_bookmarks
-- and verse_highlights — no admin override needed.
alter table public.study_notes enable row level security;

create policy "study_notes_owner_all" on public.study_notes
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
