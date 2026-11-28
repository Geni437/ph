-- Replaces the placeholder "General Fund" (00065) with the ministry's
-- real giving categories. Deactivated rather than deleted -- gifts.fund_id
-- is a FK with no cascade delete, so removing the row outright would be
-- destructive if anything already referenced it; is_active = false just
-- drops it from the member Give screen (see getFundRows in
-- giving_remote_datasource.dart).
update public.funds set is_active = false where name = 'General Fund';

insert into public.funds (name, description, sort_order, is_active) values
  ('Tithe', 'Give your tithe to support the ministry.', 0, true),
  ('Offering', 'A general offering above your tithe.', 1, true),
  ('Prophetic Seed', 'Sow a seed into the prophetic ministry.', 2, true);
