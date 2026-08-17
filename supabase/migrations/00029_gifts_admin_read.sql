-- Closes a gap found during Phase 14's own RLS audit: neither table had
-- any admin visibility at all — an admin could only see their own gifts,
-- identical to a regular member. Purely additive, SELECT-only; every
-- write to either table still happens exclusively via Stripe-triggered
-- Edge Functions using the service_role key (Phase 4's original
-- invariant, unchanged by this migration).
create policy "gifts_admin_select" on public.gifts
  for select to authenticated using (public.is_admin(auth.uid()));
create policy "recurring_gifts_admin_select" on public.recurring_gifts
  for select to authenticated using (public.is_admin(auth.uid()));
