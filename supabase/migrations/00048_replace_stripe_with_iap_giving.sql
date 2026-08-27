-- Giving now runs on Google Play Billing (Apple's equivalent to follow
-- once an Apple Developer account exists) instead of Stripe -- a
-- deliberate platform decision to use the app stores' own purchase
-- flow rather than a card form, accepting their standard revenue share
-- in exchange for it. `store_platform` anticipates Apple joining later
-- without another migration; `store_purchase_token` is Google Play's
-- purchase token (a subscription's token stays valid for its whole
-- lifetime, same role `stripe_subscription_id` played).
alter table public.gifts drop column stripe_payment_intent_id;
alter table public.gifts drop column stripe_invoice_id;
alter table public.gifts add column store_platform text check (store_platform in ('google', 'apple'));
alter table public.gifts add column store_product_id text;
alter table public.gifts add column store_purchase_token text unique;

alter table public.recurring_gifts drop column stripe_customer_id;
alter table public.recurring_gifts rename column stripe_subscription_id to store_purchase_token;
alter table public.recurring_gifts add column store_platform text check (store_platform in ('google', 'apple'));
alter table public.recurring_gifts add column store_product_id text;
