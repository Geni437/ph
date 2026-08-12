create table public.testimonies (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references public.profiles (id) on delete cascade,
  title        text,
  description  text not null check (char_length(trim(description)) between 1 and 4000),
  is_public    boolean not null default true,
  is_approved  boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create trigger trg_testimonies_set_updated_at before update on public.testimonies for each row execute function public.set_updated_at();
