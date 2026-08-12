create table public.prayer_requests (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid references public.profiles (id) on delete set null,
  ministry_id   uuid references public.ministries (id) on delete set null,
  is_anonymous  boolean not null default false,
  message       text not null check (char_length(trim(message)) between 1 and 2000),
  status        text not null default 'received' check (status in ('received', 'praying', 'answered')),
  admin_reply   text,
  replied_at    timestamptz,
  replied_by    uuid references public.profiles (id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint prayer_requests_anonymity_consistent check (
    (is_anonymous and user_id is null) or (not is_anonymous and user_id is not null)
  )
);

create trigger trg_prayer_requests_set_updated_at before update on public.prayer_requests for each row execute function public.set_updated_at();
