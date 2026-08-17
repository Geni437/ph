-- In-app notifications: an admin-authored broadcast, optionally targeted
-- to one role and/or scheduled for the future. No Firebase/FCM — this is
-- an in-app inbox only, per the client's explicit choice (no push
-- infrastructure exists anywhere in this app today).

create table public.notifications (
  id             uuid primary key default gen_random_uuid(),
  title          text not null check (char_length(trim(title)) between 1 and 120),
  body           text not null check (char_length(trim(body)) > 0),
  target_role    public.user_role,   -- null = every authenticated user
  scheduled_for  timestamptz not null default now(),
  created_by     uuid references public.profiles (id),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_notifications_set_updated_at before update on public.notifications for each row execute function public.set_updated_at();
