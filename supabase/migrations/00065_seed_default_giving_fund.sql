-- Seeds a default giving fund. The Give screen requires a `fund_id` to
-- submit a gift (gifts.fund_id and recurring_gifts.fund_id are NOT NULL
-- foreign keys, enforced again server-side in
-- supabase/functions/verify-google-purchase), but no migration has ever
-- seeded a starting row -- `funds` has been relying entirely on the
-- Admin app to create one by hand. Without it, "Give towards" has
-- nothing to show and the submit button can never enable, regardless of
-- the Google Play product/billing path, which is otherwise untouched.
insert into public.funds (name, description, sort_order, is_active)
values ('General Fund', 'Supports the ministry''s general operations.', 0, true);
