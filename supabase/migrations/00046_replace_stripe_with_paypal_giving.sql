-- Giving now runs entirely on PayPal instead of Stripe (client decision:
-- full replacement, not a second option alongside Stripe). PayPal's
-- subscription flow needs no stored "customer" the way Stripe's
-- SetupIntent/Customer pairing did -- the payer's payment method lives
-- entirely on PayPal's side once a subscription is approved.
alter table public.recurring_gifts drop column stripe_customer_id;
alter table public.recurring_gifts rename column stripe_subscription_id to paypal_subscription_id;

-- `paypal_capture_id` plays the same dual role `stripe_invoice_id` did:
-- set once for a one-time gift's capture, and used as the upsert key for
-- every individual charge a recurring subscription produces over time.
alter table public.gifts rename column stripe_payment_intent_id to paypal_order_id;
alter table public.gifts rename column stripe_invoice_id to paypal_capture_id;
