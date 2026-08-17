-- Turns a plain fund/category into an optionally goal-tracked campaign.
-- Both columns are nullable and additive — every existing fund keeps
-- working exactly as a plain giving category; setting a goal is what
-- makes the admin UI start showing progress toward it. No RLS change
-- needed — funds_admin_all/funds_select_authenticated (00010) already
-- cover every column on this table, including these two new ones.

alter table public.funds
  add column goal_amount_cents integer check (goal_amount_cents is null or goal_amount_cents > 0),
  add column campaign_ends_at timestamptz;
