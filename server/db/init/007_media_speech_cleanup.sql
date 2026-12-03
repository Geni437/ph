-- "Clean up speech": the radio removes background noise and evens out the
-- voice when it plays an item with this set (server/radio feederArgs). Never
-- for music. On by default for sermons and messages.
alter table media_items add column if not exists speech_cleanup boolean not null default false;
update media_items set speech_cleanup = true where content_type in ('sermon', 'message');
