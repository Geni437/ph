-- "Clean up speech": the radio removes background noise and evens out the
-- voice when it plays an item with this set (server/radio feederArgs). Never
-- for music. The API turns it on for NEW sermon and message uploads; items
-- already in the library keep playing exactly as before until an admin
-- ticks "Clean up speech" on them. Safe to run again.
alter table media_items add column if not exists speech_cleanup boolean not null default false;
