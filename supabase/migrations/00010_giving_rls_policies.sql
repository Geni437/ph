-- funds: same authenticated-read / admin-write shape as `categories`.
alter table public.funds enable row level security;

create policy "funds_select_authenticated" on public.funds
  for select to authenticated using (true);

create policy "funds_admin_all" on public.funds
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- gifts / recurring_gifts: owner-read-only. Deliberately no owner
-- insert/update policy — every row is written by an Edge Function using
-- the service_role key (create-payment-intent/create-subscription insert,
-- the webhook and cancel-subscription update), which bypasses RLS
-- entirely. The client only ever reads its own rows.
alter table public.gifts enable row level security;

create policy "gifts_owner_select" on public.gifts
  for select to authenticated using (auth.uid() = user_id);

alter table public.recurring_gifts enable row level security;

create policy "recurring_gifts_owner_select" on public.recurring_gifts
  for select to authenticated using (auth.uid() = user_id);
