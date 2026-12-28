-- Academy (Bible Study) audio and video lessons, played in the Prayer Watch
-- app. Never in the radio rotation or on TV.
alter table media_items drop constraint media_items_content_type_check;
alter table media_items add constraint media_items_content_type_check
  check (content_type in ('sermon', 'message', 'other', 'radio_track', 'tv_filler', 'jingle', 'study'));
