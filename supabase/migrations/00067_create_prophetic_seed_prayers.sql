-- Prayer requests submitted from the "My Prophetic Seed 2026" campaign
-- screen. Write-only from the member app's point of view (no list/detail
-- UI yet) -- the ministry queries this table directly. Deliberately not
-- the old, removed `prayer_requests`/`prayer_wall` feature (dropped in
-- the rebrand) -- this is scoped to the 2026/2027 seed campaign only.
create table public.prophetic_seed_prayers (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles (id) on delete cascade,
  category     text not null check (category in ('family', 'finances', 'health', 'career', 'salvation', 'other')),
  prayer_text  text not null check (char_length(trim(prayer_text)) between 10 and 500),
  keep_private boolean not null default true,
  created_at   timestamptz not null default now()
);

alter table public.prophetic_seed_prayers enable row level security;

create policy "seed_prayers_insert_own" on public.prophetic_seed_prayers
  for insert to authenticated
  with check (user_id = auth.uid());

create policy "seed_prayers_select_own_or_admin" on public.prophetic_seed_prayers
  for select to authenticated
  using (user_id = auth.uid() or public.is_admin(auth.uid()));
