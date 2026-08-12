# Phase 4 — Database Schema (Giving)

Three new tables, none extending Phases 1–3's schema. All writes to `gifts`/`recurring_gifts` happen exclusively through Supabase Edge Functions using the service_role key — RLS on those two tables is **read-only for the client**, with no owner-write policy at all.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) and verified with a real Stripe test-mode payment — see `TEST_REPORT.md`.

## `funds`

```sql
create table public.funds (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  description text,
  sort_order  integer not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
```
Admin-managed, same authenticated-read/admin-write shape as `categories` (Phase 3). Seeded with four sample rows (Tithe, Offering, Building Fund, Missions) — see `KNOWN_ISSUES.md`.

## `recurring_gifts`

```sql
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
```
One row per Stripe Subscription. `status` is kept in sync by two independent paths: the `cancel-subscription` function (member cancels in-app) and `stripe-webhook`'s `customer.subscription.deleted` handler (covers cancellation from Stripe's own dashboard, or Stripe canceling after repeated billing failures) — both were exercised during live verification.

## `gifts`

```sql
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
```
One row per charge — a one-time gift (`recurring_gift_id` null, keyed by `stripe_payment_intent_id`) or one recurring-gift invoice (`recurring_gift_id` set, keyed by `stripe_invoice_id`). Always inserted as `pending` by `create-payment-intent`; only `stripe-webhook` ever moves it to `succeeded`/`failed`, confirmed by live testing — a curl-created PaymentIntent that was never actually paid stayed `pending` in the database, exactly as designed, while ones completed through the real app flow flipped to `succeeded` once the webhook fired.

## Triggers

```sql
create trigger trg_funds_set_updated_at before update on public.funds for each row execute function public.set_updated_at();
create trigger trg_recurring_gifts_set_updated_at before update on public.recurring_gifts for each row execute function public.set_updated_at();
create trigger trg_gifts_set_updated_at before update on public.gifts for each row execute function public.set_updated_at();
```
Reuses Phase 1's `set_updated_at()` helper.

## RLS

```sql
alter table public.funds enable row level security;
create policy "funds_select_authenticated" on public.funds for select to authenticated using (true);
create policy "funds_admin_all" on public.funds for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

alter table public.gifts enable row level security;
create policy "gifts_owner_select" on public.gifts for select to authenticated using (auth.uid() = user_id);

alter table public.recurring_gifts enable row level security;
create policy "recurring_gifts_owner_select" on public.recurring_gifts for select to authenticated using (auth.uid() = user_id);
```
No insert/update/delete policy on `gifts`/`recurring_gifts` for any role reachable by the client — every write is service_role, which bypasses RLS entirely. This was verified in practice: the client-side `GivingRepository` only ever calls `select`.

## Sample data inserted this phase

Four `funds` rows (Tithe, Offering, Building Fund, Missions) inserted via the same Management-API-SQL pattern used for Phase 2/3 sample content. **These are placeholder fund names**, not the client's real fund list — see `KNOWN_ISSUES.md`.
