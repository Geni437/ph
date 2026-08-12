-- Giving: one-time and recurring gifts, designated to a fund. Payment
-- processing happens in Supabase Edge Functions via Stripe — these tables
-- are only ever written by those functions (service_role), never directly
-- by the client. See supabase/functions/README.md.

create table public.funds (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  description text,
  sort_order  integer not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.recurring_gifts (
  id                      uuid primary key default gen_random_uuid(),
  user_id                 uuid not null references public.profiles (id) on delete cascade,
  fund_id                 uuid not null references public.funds (id),
  amount_cents            integer not null check (amount_cents > 0),
  currency                text not null default 'usd',
  interval                text not null check (interval in ('weekly', 'monthly')),
  stripe_customer_id      text not null,
  stripe_subscription_id  text not null unique,
  status                  text not null default 'active' check (status in ('active', 'paused', 'canceled')),
  created_at              timestamptz not null default now(),
  updated_at              timestamptz not null default now()
);

-- `recurring_gift_id` is null for a one-time gift. One `gifts` row per
-- charge — a recurring gift produces a new row on every successful
-- invoice, not a single row that gets reused.
create table public.gifts (
  id                        uuid primary key default gen_random_uuid(),
  user_id                   uuid not null references public.profiles (id) on delete cascade,
  fund_id                   uuid not null references public.funds (id),
  recurring_gift_id         uuid references public.recurring_gifts (id),
  amount_cents              integer not null check (amount_cents > 0),
  currency                  text not null default 'usd',
  stripe_payment_intent_id  text unique,
  stripe_invoice_id         text unique,
  status                    text not null default 'pending' check (status in ('pending', 'succeeded', 'failed', 'refunded')),
  created_at                timestamptz not null default now(),
  updated_at                timestamptz not null default now()
);

create trigger trg_funds_set_updated_at before update on public.funds for each row execute function public.set_updated_at();
create trigger trg_recurring_gifts_set_updated_at before update on public.recurring_gifts for each row execute function public.set_updated_at();
create trigger trg_gifts_set_updated_at before update on public.gifts for each row execute function public.set_updated_at();
