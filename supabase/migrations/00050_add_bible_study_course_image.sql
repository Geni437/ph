-- Course cover image, admin-editable -- CourseLessonsScreen's cover
-- banner was a static decorative icon with no way for an admin to set
-- a real image, the same gap the client flagged for Funds too.
alter table public.bible_study_courses add column image_url text;
