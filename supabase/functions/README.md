# Edge Functions

Deno functions. None of them run on-device — the Flutter app only ever calls them via `supabase.functions.invoke(...)`.

## Giving — the only ones with access to the PayPal **secret** (`PAYPAL_CLIENT_SECRET`)

PayPal has no in-app native checkout SDK the way Stripe's `PaymentSheet` was — approval happens on a PayPal-hosted page, shown in-app via `PaypalCheckoutScreen`'s `WebView`. Every checkout is a create-then-confirm pair: create returns the approval URL; confirm is called once that page reports the member approved it, and is the actual point money moves or the recurring gift is recorded.

Both `create-paypal-order` and `create-paypal-subscription` set `application_context.landing_page = 'BILLING'` so the payer lands on PayPal's card-entry (guest checkout) page instead of a login/create-account page — without it, PayPal defaults to nudging every payer toward a PayPal account first, even for a plain Visa/Mastercard payment.

**Known limitation**: guest card checkout is reliable for one-time gifts, but PayPal's Subscriptions API generally still requires the payer to have (or create) a PayPal account for *recurring* billing — a card needs to be attached to something PayPal can charge on a schedule, and the simple hosted-approval-link flow used here doesn't support card-only recurring billing the way `create-paypal-order` can for a single charge. True guest-card recurring billing would need PayPal's separate Vault/Advanced Card Fields integration (hosted card fields embedded directly in the app, not a redirect) — a materially larger, separate piece of work if it's ever needed.

- `create-paypal-order` — one-time gift: creates a PayPal order (`intent=CAPTURE`) and inserts the matching `gifts` row as `'pending'`. Auth required.
- `capture-paypal-order` — captures a one-time order after approval — the actual charge. Auth required.
- `create-paypal-subscription` — recurring gift, step one: creates a Product+Plan scoped to this exact (fund, amount, interval) combination (gift amounts are member-chosen, not a fixed catalog, so these aren't reused across gifts) and a Subscription against it. No `recurring_gifts` row yet — the subscription starts `APPROVAL_PENDING`. Auth required.
- `confirm-paypal-subscription` — recurring gift, step two: verifies the subscription is actually `ACTIVE` on PayPal's side, then inserts the `recurring_gifts` row. Auth required.
- `cancel-paypal-subscription` — cancel a member's own recurring gift. Auth required.
- `paypal-webhook` — PayPal's callback for payment/subscription status changes; the durable source of truth (a successful `capture`/`confirm` call is not itself proof money moved or an intent to keep documented — only this webhook, or the capture/confirm response's own status, is). **Not** auth-required (`verify_jwt = false` in `supabase/config.toml`) — authenticated instead by verifying PayPal's own webhook signature via its `/v1/notifications/verify-webhook-signature` endpoint.
- `paypal-return` / `paypal-cancel` — the `return_url`/`cancel_url` PayPal's checkout redirects to. `PaypalCheckoutScreen`'s `WebView` intercepts navigation to these before they ever load, so in practice they're a fallback landing page, not part of the real flow. Not auth-required.

## Admin (Admin Dashboard v2)

- `admin-list-users` — the admin app's Users screen needs `auth.users`' `email`/`created_at`/`last_sign_in_at`, which no RLS-scoped client query can ever see (that table isn't `public.*` and has no client-facing policy at all). This function verifies the caller's JWT resolves to `profiles.role = 'admin'` (checked inside the function itself, using the service-role client to look up the caller's own profile — **not** a database RLS policy, since service-role bypasses RLS entirely), then returns every `auth.users` row joined with `profiles` (`display_name`, `avatar_url`, `role`). Read-only — an admin still changes a member's role via a normal client-side update against `profiles` (already permitted by the existing `profiles_update_admin` policy); no privileged write happens in this function. Auth required, returns 403 for a non-admin caller.

  **Deployment note**: this project has no linked Supabase CLI in the development environment this function was built in (no `supabase` binary installed, no Docker for bundling) — it was deployed via the Management API's `POST /v1/projects/{ref}/functions` endpoint directly, using a single inlined source file (the endpoint's simple `body` field doesn't support the multi-file `_shared/*` import bundling the CLI handles automatically). **The version checked into this repo (`admin-list-users/index.ts`) imports from `../_shared/` for consistency with every other function** — that's the correct, maintainable source of truth. If this function is ever redeployed via `supabase functions deploy admin-list-users` with a properly linked CLI, deploy the repo's file as-is; if redeploying via the same Management-API workaround used this session, re-inline the two `_shared` imports first (`createAdminClient`/`getAuthenticatedUser` from `supabase_admin.ts`, `jsonResponse`/`errorResponse` from `response.ts`) the same way this session did.

## Live Calls (Video Ministry)

- `mint-agora-token` — mints a short-lived Agora RTC join token. The Agora App Certificate is a secret and never ships client-side; every join goes through here. This function is also the actual authorization boundary for who may enter a given call's room — deliberately stricter than the admin dashboard's admin-wide visibility on `call_requests`/`group_calls` (any admin can see a request on the dashboard; only the assigned admin or the requester may mint a token to join that specific 1-on-1 room, and a group session requires an `approved` `group_call_participants` row or admin status). Auth required.

## Required secrets

Set via `supabase secrets set`, never committed to the repo:

```
PAYPAL_CLIENT_ID=...
PAYPAL_CLIENT_SECRET=...
PAYPAL_ENV=sandbox   # or "live"
PAYPAL_WEBHOOK_ID=...
AGORA_APP_ID=...
AGORA_APP_CERTIFICATE=...
```

`SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` are injected automatically into every Edge Function's environment by the platform and don't need to be set manually.

## Deploying

```
supabase functions deploy create-paypal-order
supabase functions deploy capture-paypal-order
supabase functions deploy create-paypal-subscription
supabase functions deploy confirm-paypal-subscription
supabase functions deploy cancel-paypal-subscription
supabase functions deploy paypal-webhook
supabase functions deploy paypal-return
supabase functions deploy paypal-cancel
supabase functions deploy mint-agora-token
```

After deploying `paypal-webhook`, register its URL (`https://<project-ref>.supabase.co/functions/v1/paypal-webhook`) as a webhook in the PayPal Developer Dashboard (**Apps & Credentials** → your app → **Add Webhook**), subscribed to: `PAYMENT.CAPTURE.COMPLETED`, `PAYMENT.CAPTURE.DENIED`, `PAYMENT.SALE.COMPLETED`, `BILLING.SUBSCRIPTION.CANCELLED`, `BILLING.SUBSCRIPTION.SUSPENDED`, `BILLING.SUBSCRIPTION.EXPIRED`. The dashboard provides a Webhook ID to use as `PAYPAL_WEBHOOK_ID`.
