-- Reverting Giving from PayPal back to Stripe -- PayPal's checkout
-- forces an account-creation prompt (password, date of birth, phone
-- verification) even in "guest" card checkout, which isn't the plain
-- card-entry experience wanted here; Stripe's PaymentSheet already gave
-- exactly that with no account required, and was working before the
-- PayPal migration.
--
-- stripe_customer_id is nullable here (the original table had it
-- `not null`) since any recurring_gifts row created during PayPal
-- testing has no Stripe customer to backfill -- a real value is set
-- again for every row create-subscription inserts.
alter table public.recurring_gifts add column stripe_customer_id text;
alter table public.recurring_gifts rename column paypal_subscription_id to stripe_subscription_id;

alter table public.gifts rename column paypal_order_id to stripe_payment_intent_id;
alter table public.gifts rename column paypal_capture_id to stripe_invoice_id;
