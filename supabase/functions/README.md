# Edge Functions

Six Deno functions. None of them run on-device — the Flutter app only ever calls them via `supabase.functions.invoke(...)`.

## Giving (Phase 4) — the only ones with access to the Stripe **secret** key

- `create-payment-intent` — one-time gift. Auth required (Supabase JWT).
- `create-setup-intent` — step one of recurring giving: creates/reuses a Stripe Customer and a SetupIntent so the client can confirm a payment method via `PaymentSheet` before billing starts. Auth required.
- `create-subscription` — step two: starts the recurring gift's billing using the Customer/payment method `create-setup-intent` set up. Auth required.
- `cancel-subscription` — cancel a member's own recurring gift. Auth required.
- `stripe-webhook` — Stripe's callback for payment/subscription status changes. **Not** auth-required (`verify_jwt = false` in `supabase/config.toml`) — authenticated instead by verifying Stripe's own request signature.

## Admin (Admin Dashboard v2)

- `admin-list-users` — the admin app's Users screen needs `auth.users`' `email`/`created_at`/`last_sign_in_at`, which no RLS-scoped client query can ever see (that table isn't `public.*` and has no client-facing policy at all). This function verifies the caller's JWT resolves to `profiles.role = 'admin'` (checked inside the function itself, using the service-role client to look up the caller's own profile — **not** a database RLS policy, since service-role bypasses RLS entirely), then returns every `auth.users` row joined with `profiles` (`display_name`, `avatar_url`, `role`). Read-only — an admin still changes a member's role via a normal client-side update against `profiles` (already permitted by the existing `profiles_update_admin` policy); no privileged write happens in this function. Auth required, returns 403 for a non-admin caller.

  **Deployment note**: this project has no linked Supabase CLI in the development environment this function was built in (no `supabase` binary installed, no Docker for bundling) — it was deployed via the Management API's `POST /v1/projects/{ref}/functions` endpoint directly, using a single inlined source file (the endpoint's simple `body` field doesn't support the multi-file `_shared/*` import bundling the CLI handles automatically). **The version checked into this repo (`admin-list-users/index.ts`) imports from `../_shared/` for consistency with every other function** — that's the correct, maintainable source of truth. If this function is ever redeployed via `supabase functions deploy admin-list-users` with a properly linked CLI, deploy the repo's file as-is; if redeploying via the same Management-API workaround used this session, re-inline the two `_shared` imports first (`createAdminClient`/`getAuthenticatedUser` from `supabase_admin.ts`, `jsonResponse`/`errorResponse` from `response.ts`) the same way this session did.

## Live Calls (Video Ministry)

- `mint-agora-token` — mints a short-lived Agora RTC join token. The Agora App Certificate is a secret and never ships client-side; every join goes through here. This function is also the actual authorization boundary for who may enter a given call's room — deliberately stricter than the admin dashboard's admin-wide visibility on `call_requests`/`group_calls` (any admin can see a request on the dashboard; only the assigned admin or the requester may mint a token to join that specific 1-on-1 room, and a group session requires an `approved` `group_call_participants` row or admin status). Auth required.

## Required secrets

Set via `supabase secrets set`, never committed to the repo:

```
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
AGORA_APP_ID=...
AGORA_APP_CERTIFICATE=...
```

`SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` are injected automatically into every Edge Function's environment by the platform and don't need to be set manually.

## Deploying

```
supabase functions deploy create-payment-intent
supabase functions deploy stripe-webhook
supabase functions deploy create-subscription
supabase functions deploy cancel-subscription
supabase functions deploy mint-agora-token
```

After deploying `stripe-webhook`, register its URL (`https://<project-ref>.supabase.co/functions/v1/stripe-webhook`) as a webhook endpoint in the Stripe Dashboard, subscribed to: `payment_intent.succeeded`, `payment_intent.payment_failed`, `invoice.paid`, `invoice.payment_failed`, `customer.subscription.deleted`. Stripe's dashboard provides the signing secret to use as `STRIPE_WEBHOOK_SECRET`.
