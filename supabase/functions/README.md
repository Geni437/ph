# Edge Functions

Deno functions. None of them run on-device — the Flutter app only ever calls them via `supabase.functions.invoke(...)`.

## Giving — the only ones with access to the Google Play service account key

Giving runs on Google Play Billing (Apple's equivalent to follow once an Apple Developer account exists) instead of a card/checkout form. The purchase itself is entirely handled by Play Billing on-device (`InAppPurchase`/`GivingPurchaseController` on the client) — these functions exist only to verify a purchase actually happened before recording it, and to cancel a subscription. Both are auth-required (Supabase JWT), unlike the old Stripe webhook — there's no external-service callback in this flow, every call originates from the app itself.

- `verify-google-purchase` — verifies a purchase/subscription against Google's own record (never trusts the client's own "it succeeded" report), acknowledges it (required within 3 days or Google auto-refunds it), and records the `gifts`/`recurring_gifts` row. Idempotent — safe to call more than once for the same purchase.
- `cancel-google-subscription` — cancels a member's own recurring gift. Stops auto-renewal at the end of the current billing period; does not revoke access or refund immediately.

**Known limitation**: `verify-google-purchase` records the *first* charge of a subscription. Every renewal after that needs Google Play's **Real-time Developer Notifications** (a Pub/Sub topic Google pushes subscription lifecycle events to) wired up to produce a new `gifts` row automatically each billing cycle — not yet built. `recurring_gifts.status` stays accurate via `cancel-google-subscription`, but ongoing per-cycle `gifts` history rows for a subscription won't appear without RTDN.

## Google Play Console + service account setup (do this first)

1. **Create the products** in Google Play Console → your app → Monetize → Products. Every id below must exist with this exact id, and its price set to match the label:
   - One-time (type: **Product**, consumable): `gift_one_time_500` ($5.00), `gift_one_time_1000` ($10.00), `gift_one_time_2000` ($20.00), `gift_one_time_5000` ($50.00), `gift_one_time_10000` ($100.00)
   - Weekly (type: **Subscription**, 1-week billing period): `gift_weekly_500`, `gift_weekly_1000`, `gift_weekly_2000`, `gift_weekly_5000`, `gift_weekly_10000` (same price tiers)
   - Monthly (type: **Subscription**, 1-month billing period): `gift_monthly_500`, `gift_monthly_1000`, `gift_monthly_2000`, `gift_monthly_5000`, `gift_monthly_10000` (same price tiers)

   The amount is encoded in the id itself (`GivingProductCatalog`/`parseGivingProductId`) — the console price is what the member is actually charged, so it must match the label or the app will show one amount and Google will charge another.

2. **Create a service account** in Google Cloud Console, in the same project linked to this Play Console app. Grant it access under Play Console → Setup → API access → link the service account → grant it **Financial data** + **Manage orders and subscriptions** permissions.

3. **Download its JSON key** and pull two values out of it: `client_email` and `private_key`.

## Required secrets

Set via `supabase secrets set`, never committed to the repo:

```
GOOGLE_SERVICE_ACCOUNT_EMAIL=...@....iam.gserviceaccount.com
GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY=-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n
GOOGLE_PLAY_PACKAGE_NAME=com.kingdomplatform.kingdom_platform
AGORA_APP_ID=...
AGORA_APP_CERTIFICATE=...
```

`GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY` needs its real newlines as literal `\n` sequences (the shared client un-escapes them) since a shell/secrets-manager value can't hold a raw multi-line PEM cleanly.

`SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` are injected automatically into every Edge Function's environment by the platform and don't need to be set manually.

## Admin (Admin Dashboard v2)

- `admin-list-users` — the admin app's Users screen needs `auth.users`' `email`/`created_at`/`last_sign_in_at`, which no RLS-scoped client query can ever see (that table isn't `public.*` and has no client-facing policy at all). This function verifies the caller's JWT resolves to `profiles.role = 'admin'` (checked inside the function itself, using the service-role client to look up the caller's own profile — **not** a database RLS policy, since service-role bypasses RLS entirely), then returns every `auth.users` row joined with `profiles` (`display_name`, `avatar_url`, `role`). Read-only — an admin still changes a member's role via a normal client-side update against `profiles` (already permitted by the existing `profiles_update_admin` policy); no privileged write happens in this function. Auth required, returns 403 for a non-admin caller.

  **Deployment note**: this project has no linked Supabase CLI in the development environment this function was built in (no `supabase` binary installed, no Docker for bundling) — it was deployed via the Management API's `POST /v1/projects/{ref}/functions` endpoint directly, using a single inlined source file (the endpoint's simple `body` field doesn't support the multi-file `_shared/*` import bundling the CLI handles automatically). **The version checked into this repo (`admin-list-users/index.ts`) imports from `../_shared/` for consistency with every other function** — that's the correct, maintainable source of truth. If this function is ever redeployed via `supabase functions deploy admin-list-users` with a properly linked CLI, deploy the repo's file as-is; if redeploying via the same Management-API workaround used this session, re-inline the two `_shared` imports first (`createAdminClient`/`getAuthenticatedUser` from `supabase_admin.ts`, `jsonResponse`/`errorResponse` from `response.ts`) the same way this session did.

## Live Calls (Video Ministry)

- `mint-agora-token` — mints a short-lived Agora RTC join token. The Agora App Certificate is a secret and never ships client-side; every join goes through here. This function is also the actual authorization boundary for who may enter a given call's room — deliberately stricter than the admin dashboard's admin-wide visibility on `call_requests`/`group_calls` (any admin can see a request on the dashboard; only the assigned admin or the requester may mint a token to join that specific 1-on-1 room, and a group session requires an `approved` `group_call_participants` row or admin status). Auth required.

## Deploying

```
supabase functions deploy verify-google-purchase
supabase functions deploy cancel-google-subscription
supabase functions deploy mint-agora-token
```
