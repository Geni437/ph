-- Community Feed: an open social feed where any member can post text
-- and/or an image, and other members can like and comment — the first
-- member-to-member (not admin-moderated-submission) social feature in
-- this app. Unlike prayer_wall_reactions (one-directional, no
-- un-reacting), likes here are a true toggle: on/off via insert/delete
-- on the same unique row, since a "like" button is conventionally
-- reversible.

create table public.community_posts (
  id          uuid primary key default gen_random_uuid(),
  author_id   uuid not null references public.profiles (id) on delete cascade,
  body        text check (body is null or char_length(trim(body)) between 1 and 2000),
  image_url   text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint community_posts_body_or_image check (body is not null or image_url is not null)
);
create index on public.community_posts (created_at desc);
create index on public.community_posts (author_id);

-- One row per (post, user) — a true toggle: liking inserts, unliking
-- deletes, same "no un-reacting" gap prayer_wall_reactions has that
-- this deliberately fixes.
create table public.community_post_likes (
  id          uuid primary key default gen_random_uuid(),
  post_id     uuid not null references public.community_posts (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (post_id, user_id)
);
create index on public.community_post_likes (post_id);

create table public.community_post_comments (
  id          uuid primary key default gen_random_uuid(),
  post_id     uuid not null references public.community_posts (id) on delete cascade,
  author_id   uuid not null references public.profiles (id) on delete cascade,
  body        text not null check (char_length(trim(body)) between 1 and 1000),
  created_at  timestamptz not null default now()
);
create index on public.community_post_comments (post_id);

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_community_posts_set_updated_at before update on public.community_posts for each row execute function public.set_updated_at();
