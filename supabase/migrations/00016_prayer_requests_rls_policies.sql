alter table public.prayer_requests enable row level security;

-- A member may submit a request. The check clause is what actually makes
-- anonymity work: if is_anonymous is true, user_id must be null (so
-- there is nothing in the row to trace back to them); if false, user_id
-- must be their own id (no submitting a non-anonymous request "as"
-- someone else). Being authenticated is still required to insert at
-- all -- anonymity hides identity from readers, it doesn't mean
-- unauthenticated write access.
create policy "prayer_requests_self_insert" on public.prayer_requests for insert to authenticated
  with check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id = auth.uid())
  );

-- A member sees their own non-anonymous requests (an anonymous row has
-- no user_id, so this predicate naturally never matches one -- there is
-- nothing to "see as yours" once you've submitted anonymously, which is
-- the intended, structural behavior, not a gap).
create policy "prayer_requests_self_select" on public.prayer_requests for select to authenticated
  using (auth.uid() = user_id);

-- A ministry's leader may view (not decide on) requests tagged to their
-- ministry -- read-only, same is_ministry_leader() helper Phase 6
-- introduced. Content is visible regardless of is_anonymous; only the
-- requester's identity is ever hidden (enforced by user_id being null,
-- not by this policy).
create policy "prayer_requests_leader_select" on public.prayer_requests for select to authenticated
  using (ministry_id is not null and public.is_ministry_leader(ministry_id, auth.uid()));

-- Admins: full access, including setting status/admin_reply -- the only
-- role that can decide on a request this phase.
create policy "prayer_requests_admin_all" on public.prayer_requests for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- New, narrowly-scoped additive profiles policy (mirrors Phase 6's
-- profiles_select_by_ministry_leader): a ministry leader must be able to
-- read the display name of a non-anonymous requester who tagged their
-- ministry, so the leader's view can show who to pray for by name
-- instead of a bare user id.
create policy "profiles_select_by_prayer_request_leader" on public.profiles for select to authenticated
  using (exists (
    select 1 from public.prayer_requests pr
    join public.ministries m on m.id = pr.ministry_id
    where pr.user_id = profiles.id and m.leader_id = auth.uid()
  ));
