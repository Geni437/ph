-- Church Settings: a single mutable row describing the church itself
-- (name, contact details, socials, about text, logo) for the new admin
-- "Settings" screen. Same singleton-row shape live_stream_status already
-- established in 00005 — one row, seeded here, never inserted/deleted
-- again, only ever updated.

create table public.church_settings (
  id             uuid primary key default gen_random_uuid(),
  church_name    text not null check (char_length(trim(church_name)) between 1 and 120),
  address        text,
  phone          text,
  email          text,
  website_url    text,
  facebook_url   text,
  instagram_url  text,
  youtube_url    text,
  about_text     text,
  logo_url       text,
  updated_at     timestamptz not null default now()
);

insert into public.church_settings (church_name) values ('Awaken City Church');

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_church_settings_set_updated_at before update on public.church_settings for each row execute function public.set_updated_at();
