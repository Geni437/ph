-- Demo content for Live TV so there's something to see immediately,
-- rather than requiring the admin to type it in by hand first. Both
-- rows are plain data in already admin-editable tables (live_stream_status,
-- live_tv_programs) -- the admin can change or remove any of this from
-- the Live TV admin screen at any time, same as anything else there.
--
-- Stream is CatholicTV's verified public HLS feed (a real, currently
-- reachable 24/7 Catholic TV network -- confirmed via manifest fetch).
-- The weekly grid below is a representative demo schedule, not scraped
-- from CatholicTV's actual (JS-rendered, non-scrapable) program guide.
update public.live_stream_status set
  is_live = true,
  title = 'CatholicTV Network (Live)',
  stream_url = 'https://catholictvhd-lh.akamaized.net/hls/live/2043390/CTVLiveHD/master.m3u8';

insert into public.live_tv_programs (title, description, day_of_week, start_time, end_time, is_live, sort_order) values
  ('Sunday Mass', 'Live broadcast of the Sunday liturgy.', 0, '09:00', '10:00', true, 0),
  ('The Rosary', 'The Rosary prayed live.', 0, '18:00', '18:30', true, 1),
  ('Daily Mass', 'Live daily Mass broadcast.', 1, '08:00', '09:00', true, 0),
  ('Bible Study Hour', 'A weekly walkthrough of scripture.', 1, '19:00', '20:00', false, 1),
  ('Daily Mass', 'Live daily Mass broadcast.', 2, '08:00', '09:00', true, 0),
  ('Praise & Worship', 'An hour of worship music.', 2, '19:00', '20:00', false, 1),
  ('Daily Mass', 'Live daily Mass broadcast.', 3, '08:00', '09:00', true, 0),
  ('Youth Ministry Spotlight', 'Stories and teaching for young believers.', 3, '19:00', '20:00', false, 1),
  ('Daily Mass', 'Live daily Mass broadcast.', 4, '08:00', '09:00', true, 0),
  ('The Rosary', 'The Rosary prayed live.', 4, '18:00', '18:30', true, 1),
  ('Daily Mass', 'Live daily Mass broadcast.', 5, '08:00', '09:00', true, 0),
  ('Evening Reflections', 'A quiet close to the week in prayer.', 5, '19:00', '19:30', false, 1),
  ('Saturday Vigil Mass', 'Live vigil Mass broadcast.', 6, '17:00', '18:00', true, 0),
  ('This Week in Faith', 'A recap of the week''s ministry news.', 6, '20:00', '20:30', false, 1);
