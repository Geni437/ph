alter table public.testimonies enable row level security;

-- Self-service CRUD, same shape Phase 10 established for dream_entries —
-- but the self_insert/self_update check clauses are the load-bearing
-- piece here: a member's own write can never set is_approved to true,
-- the same privilege-escalation-proof-by-construction reasoning Phase 7's
-- prayer_requests_self_insert/_update used for status = 'pending'. One
-- direct, useful consequence: editing a previously-approved testimony
-- automatically un-approves it (any self-write forces is_approved back
-- to false), requiring re-review — without needing a trigger.
create policy "testimonies_self_select" on public.testimonies
  for select to authenticated using (auth.uid() = user_id);
create policy "testimonies_self_insert" on public.testimonies
  for insert to authenticated
  with check (auth.uid() = user_id and not is_approved);
create policy "testimonies_self_update" on public.testimonies
  for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id and not is_approved);
create policy "testimonies_self_delete" on public.testimonies
  for delete to authenticated using (auth.uid() = user_id);

-- Everyone sees an approved public testimony — the new "visible to all
-- members, not just admins" tier this table introduces.
create policy "testimonies_public_select" on public.testimonies
  for select to authenticated using (is_public and is_approved);

-- Admin review: sees every public-marked testimony regardless of
-- approval (to moderate the pending queue), can approve, and can
-- delete/reject — scoped to is_public so a private testimony is never
-- visible to or touchable by an admin, the same "admin only if shared"
-- shape Phase 10 established, extended with delete for moderation
-- (Phase 8's precedent for public-facing content).
create policy "testimonies_admin_select_public" on public.testimonies
  for select to authenticated using (public.is_admin(auth.uid()) and is_public);
create policy "testimonies_admin_approve_public" on public.testimonies
  for update to authenticated
  using (public.is_admin(auth.uid()) and is_public)
  with check (public.is_admin(auth.uid()) and is_public);
create policy "testimonies_admin_moderate_public" on public.testimonies
  for delete to authenticated using (public.is_admin(auth.uid()) and is_public);

-- Same additive-policy pattern as 00023's Phase 8 fix, scoped to this
-- table's own relationship: any authenticated member can see the profile
-- of someone with at least one approved public testimony.
create policy "profiles_select_by_approved_testimony" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.testimonies t
    where t.user_id = profiles.id and t.is_public and t.is_approved
  ));
