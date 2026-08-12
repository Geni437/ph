# Giving Edge Functions

Four Deno functions backing Phase 4 (Giving). None of them run on-device — the Flutter app only ever calls them via `supabase.functions.invoke(...)`, and they're the only code with access to the Stripe **secret** key.

- `create-payment-intent` — one-time gift. Auth required (Supabase JWT).
- `create-setup-intent` — step one of recurring giving: creates/reuses a Stripe Customer and a SetupIntent so the client can confirm a payment method via `PaymentSheet` before billing starts. Auth required.
- `create-subscription` — step two: starts the recurring gift's billing using the Customer/payment method `create-setup-intent` set up. Auth required.
- `cancel-subscription` — cancel a member's own recurring gift. Auth required.
- `stripe-webhook` — Stripe's callback for payment/subscription status changes. **Not** auth-required (`verify_jwt = false` in `supabase/config.toml`) — authenticated instead by verifying Stripe's own request signature.

## Required secrets

Set via `supabase secrets set`, never committed to the repo:

```
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
```

`SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` are injected automatically into every Edge Function's environment by the platform and don't need to be set manually.

## Deploying

```
supabase functions deploy create-payment-intent
supabase functions deploy stripe-webhook
supabase functions deploy create-subscription
supabase functions deploy cancel-subscription
```

After deploying `stripe-webhook`, register its URL (`https://<project-ref>.supabase.co/functions/v1/stripe-webhook`) as a webhook endpoint in the Stripe Dashboard, subscribed to: `payment_intent.succeeded`, `payment_intent.payment_failed`, `invoice.paid`, `invoice.payment_failed`, `customer.subscription.deleted`. Stripe's dashboard provides the signing secret to use as `STRIPE_WEBHOOK_SECRET`.
