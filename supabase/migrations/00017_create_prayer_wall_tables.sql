create table public.prayer_wall_posts (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid references public.profiles (id) on delete set null,
  is_anonymous  boolean not null default false,
  message       text not null check (char_length(trim(message)) between 1 and 2000),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint prayer_wall_posts_anonymity_consistent check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id is not null)
  )
);

create table public.prayer_wall_reactions (
  id          uuid primary key default gen_random_uuid(),
  post_id     uuid not null references public.prayer_wall_posts (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (post_id, user_id)
);

create trigger trg_prayer_wall_posts_set_updated_at before update on public.prayer_wall_posts for each row execute function public.set_updated_at();
