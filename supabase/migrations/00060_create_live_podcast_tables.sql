-- A Live Podcast session: admin starts a live audio-only broadcast
-- (reusing the same agora_rtc_engine dependency live_calls already uses,
-- in Agora's live-broadcasting profile — host publishes, audience only
-- subscribes), members join while it's live, and it's recorded via
-- Agora Cloud Recording; on end, the recording is published as a new
-- `sermons` row (see `is_live_recording` below) rather than a parallel
-- content table.
create table public.live_podcast_sessions (
  id                    uuid primary key default gen_random_uuid(),
  host_id               uuid not null references public.profiles (id) on delete cascade,
  title                 text not null check (char_length(trim(title)) between 1 and 120),
  channel_name          text not null unique,
  status                text not null default 'scheduled'
                          check (status in ('scheduled', 'live', 'ended', 'cancelled')),
  scheduled_at          timestamptz,
  started_at            timestamptz,
  ended_at              timestamptz,
  -- Agora Cloud Recording's own resource/session ids, needed to call
  -- its stop-recording endpoint later — opaque to the client.
  recording_resource_id text,
  recording_sid         text,
  published_sermon_id   uuid references public.sermons (id) on delete set null,
  created_at            timestamptz not null default now()
);

create index live_podcast_sessions_status_idx on public.live_podcast_sessions (status);

-- The recorded broadcast is published as an ordinary sermon row
-- (audio_url = the recording) rather than a separate table — this flag
-- is purely a UI "Recorded from a live podcast" badge.
alter table public.sermons add column is_live_recording boolean not null default false;
