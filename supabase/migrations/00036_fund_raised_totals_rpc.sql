-- A privacy-safe aggregate for the member Giving screen's campaign
-- progress bars ("$X raised of $Y goal"). `gifts` rows are admin-only
-- to SELECT directly (gifts_admin_select, migration 00009/00010) since
-- an individual row identifies who gave and how much — this function
-- only ever returns a SUM per fund, never an individual gift, so it's
-- safe to expose to every authenticated member via SECURITY DEFINER.
create or replace function public.get_fund_raised_totals()
returns table (fund_id uuid, raised_cents bigint)
language sql
security definer
set search_path = public
stable
as $$
  select gifts.fund_id, sum(gifts.amount_cents)::bigint as raised_cents
  from public.gifts
  where gifts.status = 'succeeded'
  group by gifts.fund_id;
$$;

grant execute on function public.get_fund_raised_totals() to authenticated;
