-- One row per authenticated user; extends auth.users with public-safe
-- profile data. New signups default to 'member' and must be explicitly
-- promoted to 'admin'.
create type public.user_role as enum ('member', 'admin');

create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  display_name  text not null check (char_length(trim(display_name)) between 1 and 80),
  avatar_url    text,
  role          public.user_role not null default 'member',
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

comment on table public.profiles is 'One row per authenticated user; extends auth.users with public-safe profile data.';
