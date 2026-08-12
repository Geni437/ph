-- Retrofit: prayer_wall_posts was shipped in Phase 8 assuming any member
-- can see any other poster's real name, but no profiles policy was ever
-- written for that relationship — it only appeared to work because the
-- one real account used for cross-account testing also happened to be a
-- ministry leader, incidentally covered by profiles_select_ministry_leaders.
-- Confirmed live with a genuine non-admin, non-leader account: an embedded
-- profiles(display_name) join on another member's own (non-anonymous) wall
-- post returns null. This policy is purely additive (OR'd with every
-- existing profiles policy) and scoped to exactly this relationship —
-- anonymous posts have a null user_id, so an anonymous poster's identity
-- can never be exposed through it.
create policy "profiles_select_by_wall_post_author" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.prayer_wall_posts p where p.user_id = profiles.id
  ));
