-- Ministries: a directory of small groups/ministries with approval-gated
-- membership. First phase where a plain member (a ministry's leader)
-- needs elevated, per-resource access to someone else's data without
-- being an admin.

create table public.ministry_categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.ministries (
  id                uuid primary key default gen_random_uuid(),
  name              text not null check (char_length(trim(name)) between 1 and 120),
  description       text,
  meeting_schedule  text,   -- free text, e.g. "Sundays at 9am"
  location          text,
  image_url         text,
  category_id       uuid references public.ministry_categories (id),
  leader_id         uuid references public.profiles (id),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

-- One row per (ministry, user). Re-requesting after a decline upserts
-- the same row back to 'pending' rather than inserting a duplicate.
-- Leaving/removal is not a status — it deletes the row outright.
create table public.ministry_members (
  id            uuid primary key default gen_random_uuid(),
  ministry_id   uuid not null references public.ministries (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  status        text not null default 'pending' check (status in ('pending', 'approved', 'declined')),
  requested_at  timestamptz not null default now(),
  decided_at    timestamptz,
  decided_by    uuid references public.profiles (id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (ministry_id, user_id)
);

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_ministry_categories_set_updated_at before update on public.ministry_categories for each row execute function public.set_updated_at();
create trigger trg_ministries_set_updated_at before update on public.ministries for each row execute function public.set_updated_at();
create trigger trg_ministry_members_set_updated_at before update on public.ministry_members for each row execute function public.set_updated_at();
