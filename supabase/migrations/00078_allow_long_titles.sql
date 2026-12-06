-- Sermon and programme titles copied from video names often run past 160
-- characters; saving them failed. Keep them (up to 500).
alter table public.sermons drop constraint sermons_title_check;
alter table public.sermons add constraint sermons_title_check
  check (char_length(trim(title)) between 1 and 500);
alter table public.live_tv_programs drop constraint live_tv_programs_title_check;
alter table public.live_tv_programs add constraint live_tv_programs_title_check
  check (char_length(trim(title)) between 1 and 500);
