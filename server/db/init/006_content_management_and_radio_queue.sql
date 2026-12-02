-- Content management (edit, delete, replace, rotation order) and the radio
-- studio's tools (play next, cartwall jingles, "up next").

-- Jingles, station IDs and sound effects for the radio studio's cartwall. They
-- never play in the rotation; the admin app plays them over a live microphone.
alter table media_items drop constraint media_items_content_type_check;
alter table media_items add constraint media_items_content_type_check
  check (content_type in ('sermon', 'message', 'other', 'radio_track', 'tv_filler', 'jingle'));

-- The order radio tracks (and TV fillers, and cartwall jingles) play or appear in.
-- Unset sorts after set ones, oldest first, as before.
alter table media_items add column if not exists sort_order integer;

-- "Play next": tracks an admin queued from the studio. The station plays the
-- head of the queue after the current item (before the rotation), and deletes
-- the row as it starts.
create table if not exists radio_queue (
  id uuid primary key default gen_random_uuid(),
  media_item_id uuid not null references media_items(id) on delete cascade,
  position integer not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists radio_queue_position_idx on radio_queue (position, created_at);

-- What the station will play after the current item, for the studio's "up next".
alter table radio_now add column if not exists next_title text;
