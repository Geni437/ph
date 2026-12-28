-- Removes the Prayer Watch demo data created 2026-12-28 (slots and points cascade).
delete from public.pw_watches
 where created_by = 'b1170341-f5d8-4557-958b-09019e21f40f'
   and (title, starts_at) in (('Monday Night Watch', '2026-12-28 18:00+02'),
                              ('Crossover Watch', '2026-12-31 18:00+02'),
                              ('Weekend Watch', '2027-01-08 18:00+02'));
