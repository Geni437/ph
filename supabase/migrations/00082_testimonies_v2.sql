-- Testimonies v2: staff post testimonies (picture, title, story) and publish
-- them; everyone, signed out included, reads published ones; signed-in
-- members react with a heart or a thumbs-up, one reaction each. Members only
-- see counts. The old member-submission shape is removed; the table was
-- empty when this ran.

-- testimonies ----------------------------------------------------------
-- The old shape let any member read the profile (email, phone) of anyone
-- with an approved testimony. Members never read profiles through this
-- feature now.
drop policy if exists "profiles_select_by_approved_testimony" on public.profiles;

drop policy if exists "testimonies_admin_approve_public" on public.testimonies;
drop policy if exists "testimonies_admin_moderate_public" on public.testimonies;
drop policy if exists "testimonies_admin_select_public" on public.testimonies;
drop policy if exists "testimonies_public_select" on public.testimonies;
drop policy if exists "testimonies_self_delete" on public.testimonies;
drop policy if exists "testimonies_self_insert" on public.testimonies;
drop policy if exists "testimonies_self_select" on public.testimonies;
drop policy if exists "testimonies_self_update" on public.testimonies;

alter table public.testimonies alter column user_id drop not null;
alter table public.testimonies drop constraint if exists testimonies_user_id_fkey;
alter table public.testimonies
  add constraint testimonies_user_id_fkey foreign key (user_id) references public.profiles (id) on delete set null;

update public.testimonies set title = left(description, 200) where title is null or trim(title) = '';
alter table public.testimonies alter column title set not null;
alter table public.testimonies
  add constraint testimonies_title_length check (char_length(trim(title)) between 1 and 200);

alter table public.testimonies add column if not exists image_url text;
alter table public.testimonies rename column is_approved to is_published;
alter table public.testimonies drop column if exists is_public;

create index if not exists idx_testimonies_published_created on public.testimonies (is_published, created_at desc);

create policy "testimonies_select_published" on public.testimonies
  for select to anon, authenticated using (is_published);

create policy "testimonies_admin_all" on public.testimonies
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- testimony_reactions ----------------------------------------------------
create table public.testimony_reactions (
  testimony_id uuid not null references public.testimonies (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  kind         text not null check (kind in ('heart', 'thumbs_up')),
  created_at   timestamptz not null default now(),
  primary key (testimony_id, user_id)
);

create index idx_testimony_reactions_user on public.testimony_reactions (user_id);

alter table public.testimony_reactions enable row level security;

create policy "testimony_reactions_owner_select" on public.testimony_reactions
  for select to authenticated using (user_id = auth.uid());

create policy "testimony_reactions_owner_insert" on public.testimony_reactions
  for insert to authenticated
  with check (
    user_id = auth.uid()
    and exists (select 1 from public.testimonies t where t.id = testimony_id and t.is_published)
  );

create policy "testimony_reactions_owner_update" on public.testimony_reactions
  for update to authenticated
  using (user_id = auth.uid())
  with check (
    user_id = auth.uid()
    and exists (select 1 from public.testimonies t where t.id = testimony_id and t.is_published)
  );

create policy "testimony_reactions_owner_delete" on public.testimony_reactions
  for delete to authenticated using (user_id = auth.uid());

create policy "testimony_reactions_admin_select" on public.testimony_reactions
  for select to authenticated using (public.is_admin(auth.uid()));

-- Counts for members: hearts, thumbs and the caller's own reaction.
create or replace function public.testimony_reaction_counts(p_ids uuid[])
returns table (testimony_id uuid, hearts int, thumbs int, my_reaction text)
language sql
stable
security definer
set search_path = public
as $$
  select t.id,
         count(r.user_id) filter (where r.kind = 'heart')::int,
         count(r.user_id) filter (where r.kind = 'thumbs_up')::int,
         max(r.kind) filter (where r.user_id = auth.uid())
  from public.testimonies t
  left join public.testimony_reactions r on r.testimony_id = t.id
  where t.id = any (p_ids) and t.is_published
  group by t.id;
$$;

revoke all on function public.testimony_reaction_counts(uuid[]) from public;
grant execute on function public.testimony_reaction_counts(uuid[]) to anon, authenticated;
