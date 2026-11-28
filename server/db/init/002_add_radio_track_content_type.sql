-- Phase 4 (radio): radio tracks reuse the Phase 1 media_items/upload
-- pipeline rather than a separate upload path — this just widens the
-- content_type check constraint to allow them.
alter table media_items drop constraint media_items_content_type_check;
alter table media_items add constraint media_items_content_type_check
  check (content_type in ('sermon', 'message', 'other', 'radio_track'));
