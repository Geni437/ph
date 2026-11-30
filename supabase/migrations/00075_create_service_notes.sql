-- Personal notes a member takes while watching a service, kept so they can
-- come back to them later. One note per member per service: the Live
-- Service screen saves as they type. `segment_id` ties the note to the
-- broadcast; `sermon_id` is for notes taken on a sermon or a replay.
-- `title` and `service_date` are copied in when the note is first saved,
-- so a note still reads properly if the broadcast row is later deleted.
-- Same owner-only shape as study_notes.
create table public.service_notes (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  segment_id    uuid references public.live_tv_segments (id) on delete set null,
  sermon_id     uuid references public.sermons (id) on delete set null,
  title         text not null default '',
  service_date  timestamptz,
  note_text     text not null default '' check (char_length(note_text) <= 20000),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint service_notes_user_segment_unique unique (user_id, segment_id)
);

create index service_notes_user_updated_idx
  on public.service_notes (user_id, updated_at desc);

create trigger service_notes_set_updated_at
  before update on public.service_notes
  for each row execute function public.set_updated_at();

alter table public.service_notes enable row level security;

create policy "service_notes_owner_all" on public.service_notes
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
