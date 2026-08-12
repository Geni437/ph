-- Every prior migration since Phase 1 relied on Postgres's automatic
-- primary-key index plus whatever composite unique() constraint each
-- table happened to declare — neither of which covers most foreign-key
-- filter columns actually used by the app's own queries (e.g. "lessons
-- for a course", "my prayer requests", "my gifts"). A live audit this
-- phase (information_schema FK list cross-referenced against
-- pg_indexes) found 24 FK columns with no usable index at all. Adding
-- them is purely additive and low-risk — an index never changes a
-- query's result, only its cost — so this is one migration, no data
-- changes, no RLS changes.
create index if not exists idx_announcements_created_by on public.announcements (created_by);

create index if not exists idx_bible_study_lesson_progress_user_id on public.bible_study_lesson_progress (user_id);
create index if not exists idx_bible_study_lessons_course_id on public.bible_study_lessons (course_id);

create index if not exists idx_dream_entries_user_id on public.dream_entries (user_id);
create index if not exists idx_dream_entries_tag_id on public.dream_entries (tag_id);
create index if not exists idx_dream_entries_replied_by on public.dream_entries (replied_by);

create index if not exists idx_event_rsvps_user_id on public.event_rsvps (user_id);
create index if not exists idx_events_category_id on public.events (category_id);

create index if not exists idx_gifts_user_id on public.gifts (user_id);
create index if not exists idx_gifts_fund_id on public.gifts (fund_id);
create index if not exists idx_gifts_recurring_gift_id on public.gifts (recurring_gift_id);

create index if not exists idx_growth_habit_logs_user_id on public.growth_habit_logs (user_id);

create index if not exists idx_ministries_category_id on public.ministries (category_id);
create index if not exists idx_ministries_leader_id on public.ministries (leader_id);
create index if not exists idx_ministry_members_user_id on public.ministry_members (user_id);
create index if not exists idx_ministry_members_decided_by on public.ministry_members (decided_by);

create index if not exists idx_prayer_requests_user_id on public.prayer_requests (user_id);
create index if not exists idx_prayer_requests_ministry_id on public.prayer_requests (ministry_id);
create index if not exists idx_prayer_requests_replied_by on public.prayer_requests (replied_by);

create index if not exists idx_prayer_wall_posts_user_id on public.prayer_wall_posts (user_id);
create index if not exists idx_prayer_wall_reactions_user_id on public.prayer_wall_reactions (user_id);

create index if not exists idx_recurring_gifts_user_id on public.recurring_gifts (user_id);
create index if not exists idx_recurring_gifts_fund_id on public.recurring_gifts (fund_id);

create index if not exists idx_sermon_bookmarks_sermon_id on public.sermon_bookmarks (sermon_id);
create index if not exists idx_sermon_playback_progress_sermon_id on public.sermon_playback_progress (sermon_id);
create index if not exists idx_sermons_category_id on public.sermons (category_id);

create index if not exists idx_testimonies_user_id on public.testimonies (user_id);
