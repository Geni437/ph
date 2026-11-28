-- Singleton config row for the "My Prophetic Seed 2026" campaign screen.
-- The Flutter app currently hardcodes this content (see
-- lib/features/prophetic_seed/presentation/screens/prophetic_seed_screen.dart)
-- since nothing managed it when that screen was built. This table is step
-- one of making it admin-editable; the Flutter screen itself still needs
-- a follow-up change to read from here instead of its hardcoded strings.
create table public.prophetic_seed_campaign (
  id                        smallint primary key default 1 check (id = 1),
  hero_title                text not null default 'My Prophetic Seed 2026',
  hero_subtitle             text not null default 'The seed of faith, the year of new beginnings',
  theme_scripture_reference text not null default 'Genesis 8:22 · KJV',
  theme_scripture_text      text not null default 'While the earth remaineth, seedtime and harvest, and cold and heat, and summer and winter, and day and night shall not cease.',
  service_date              text,
  service_time              text,
  updated_at                timestamptz not null default now()
);

insert into public.prophetic_seed_campaign (id) values (1);

create trigger trg_prophetic_seed_campaign_set_updated_at
  before update on public.prophetic_seed_campaign
  for each row execute function public.set_updated_at();

alter table public.prophetic_seed_campaign enable row level security;

create policy "seed_campaign_select_authenticated" on public.prophetic_seed_campaign
  for select to authenticated using (true);

create policy "seed_campaign_admin_update" on public.prophetic_seed_campaign
  for update to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));
