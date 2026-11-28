-- One persistent 24/7-style audio channel, admin-configurable — a
-- singleton row, same shape as `live_stream_status`. Kept as its own
-- table rather than folded into `church_settings`, which holds
-- name/contact-info fields, not a media stream concern.
create table public.radio_settings (
  id                uuid primary key default gen_random_uuid(),
  stream_url        text,
  is_live           boolean not null default false,
  now_playing_label text,
  updated_at        timestamptz not null default now()
);

insert into public.radio_settings (is_live) values (false);
