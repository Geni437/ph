-- Awaken Prayer Watch: one row per live prayer session (an hour, or the part
-- of it that was prayed). Written by the API's live engine; read for the
-- office's status view and members' "hours prayed".
create table if not exists pw_sessions (
  id             bigserial primary key,
  watch_id       uuid not null,
  slot_id        uuid not null,
  member_id      uuid not null,
  started_at     timestamptz not null default now(),
  ended_at       timestamptz,
  end_reason     text check (end_reason in ('ended', 'dropped', 'handover', 'replaced')),
  peak_listeners int not null default 0,
  amen_count     int not null default 0
);
create unique index if not exists pw_sessions_open_slot on pw_sessions (slot_id) where ended_at is null;
create index if not exists pw_sessions_member on pw_sessions (member_id);
create index if not exists pw_sessions_watch on pw_sessions (watch_id);
