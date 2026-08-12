create table public.dream_tags (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.dream_entries (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid not null references public.profiles (id) on delete cascade,
  tag_id                uuid references public.dream_tags (id),
  title                 text,
  description           text not null check (char_length(trim(description)) between 1 and 4000),
  dream_date            date not null,
  mood                  text check (mood in ('peaceful', 'unsettling', 'confusing', 'joyful', 'other')),
  interpretation_notes  text,
  is_shared             boolean not null default false,
  interpretation_reply  text,
  replied_at            timestamptz,
  replied_by            uuid references public.profiles (id),
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create trigger trg_dream_tags_set_updated_at before update on public.dream_tags for each row execute function public.set_updated_at();
create trigger trg_dream_entries_set_updated_at before update on public.dream_entries for each row execute function public.set_updated_at();
