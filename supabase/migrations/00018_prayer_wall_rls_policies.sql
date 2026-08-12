alter table public.prayer_wall_posts enable row level security;

-- Public within the app: every authenticated member can read every
-- post — this is the wall's whole point, unlike prayer_requests'
-- self/leader/admin-scoped reads.
create policy "prayer_wall_posts_select_authenticated" on public.prayer_wall_posts
  for select to authenticated using (true);

-- Same anonymity-enforcing check clause as Phase 7's prayer_requests_self_insert.
create policy "prayer_wall_posts_self_insert" on public.prayer_wall_posts
  for insert to authenticated
  with check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id = auth.uid())
  );

-- Moderation: admin can delete (or, via the same policy, edit/insert)
-- any post — the same is_admin() shape every table's admin policy uses.
create policy "prayer_wall_posts_admin_all" on public.prayer_wall_posts
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

alter table public.prayer_wall_reactions enable row level security;

-- Public read, same reasoning as posts — needed so every client can
-- compute/display a post's praying count and whether the signed-in
-- user has already reacted.
create policy "prayer_wall_reactions_select_authenticated" on public.prayer_wall_reactions
  for select to authenticated using (true);

create policy "prayer_wall_reactions_self_insert" on public.prayer_wall_reactions
  for insert to authenticated with check (auth.uid() = user_id);

create policy "prayer_wall_reactions_admin_all" on public.prayer_wall_reactions
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
