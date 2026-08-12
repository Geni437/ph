# Phase 4 — Architecture Summary (Giving)

## Scope

The first phase to touch real money: one-time and recurring giving via Stripe, with fund designation (Tithe, Offering, Building Fund, Missions) and an in-app giving history. Also the first phase to introduce **Supabase Edge Functions** — payment-intent/subscription creation and webhook handling happen server-side, never with a secret key on-device.

No detailed spec for this phase survived from the original brief — only the phase name "Giving" and an inert "Give" quick-action tile in `church_hub`. Scope was confirmed directly with the client before implementation:
- **Payment gateway: Stripe** — `flutter_stripe`'s `PaymentSheet`, supporting card entry and (where the platform provides it) Apple Pay/Google Pay.
- **Full feature set**: one-time giving, recurring (subscription) giving, and fund designation — not a stripped-down MVP.
- **In-app giving history only** this phase — no PDF receipts or emailed statements.
- **Currency defaults to USD** (`amount_cents` as an integer in the smallest currency unit, `currency` as a column) — trivially changeable later.

## Why webhooks, not client-side confirmation

A gift's `succeeded` status is set only by a **webhook** Edge Function verifying Stripe's signature — never by the Flutter app after `presentPaymentSheet()` returns success. The client can lose connectivity or be killed after payment but before it reports success; the webhook is the only reliable source of truth. This was proven out during live verification: `gifts` rows are inserted as `pending` by `create-payment-intent` and only flipped to `succeeded` once `stripe-webhook` receives `payment_intent.succeeded` — confirmed by direct database inspection during testing, not just by trusting the app's own success message. Recurring giving uses Stripe **Subscriptions** for the same reason — Stripe's own billing engine handles retries and dunning, and `invoice.paid`/`customer.subscription.deleted` webhooks keep `recurring_gifts` in sync even if a member cancels from Stripe's own dashboard rather than the app.

## New feature: `lib/features/giving/`

- **Domain**: `Fund`, `Gift` (+ `GiftStatus`), `RecurringGift` (+ `GivingInterval`, `RecurringGiftStatus`) entities. Two contracts:
  - `GivingRepository` — Supabase reads only (`getFunds`, `getGiftHistory`, `getRecurringGifts`), same "one repository, one cohesive concept" shape as `LiveChurchRepository`.
  - `GivingPaymentService` — deliberately separate, drives Stripe's SDK and calls the Edge Functions; never touches a Supabase table directly. Same reasoning `DownloadRepository` used in Phase 3 for being the architecture's "odd one out."
- **Data**: `GivingRemoteDataSource` + `GivingRepositoryImpl` (colocated provider, null-datasource-safe); `GivingPaymentServiceImpl` (wraps `supabase.functions.invoke` + `flutter_stripe`'s `PaymentSheet`/`SetupIntent`).
- **Presentation**: `fundsProvider`, `giftHistoryProvider`, `recurringGiftsProvider` (plain fetches); `GivingForm` (a Notifier holding the in-progress fund/amount/frequency selection); `GivingViewModel` (orchestrates `giveOnce`/`giveRecurring`, same `AsyncValue<void>` shape as `LoginViewModel`); `RecurringGiftCancelViewModel` (family-keyed by `recurringGiftId`, so canceling one recurring gift doesn't put every tile in a list into a loading state).
- **Screens**: `GivingScreen` (fund/amount/frequency + the actual Stripe `PaymentSheet` flow), `GivingHistoryScreen` (Past Gifts + Recurring tabs, same two-tabs-one-screen shape as Phase 3's `MySermonsScreen`).

## The recurring-gift flow, concretely

Two Edge Functions, not one, because Stripe's `SetupIntent` (confirm a payment method) and `Subscription` (start billing) are genuinely separate steps:
1. `create-setup-intent` — finds-or-creates a Stripe Customer, returns a `SetupIntent` client secret.
2. Client presents `PaymentSheet` in setup mode, then calls `Stripe.instance.retrieveSetupIntent(...)` to get the confirmed `paymentMethodId`.
3. `create-subscription` — creates a Stripe `Product` + a `Subscription` with a dynamic `price_data` amount (gift amounts are member-chosen, not a fixed catalog), and inserts the `recurring_gifts` row.

A one-time gift only needs step 1's PaymentIntent equivalent (`create-payment-intent`) — no Customer/SetupIntent involved, since there's nothing to save for later.

## Design decisions worth calling out

- **`currentUserIdProvider` moved from `live_church` to `auth`.** It was `live_church`-scoped when only that feature needed it in Phase 3; `giving` needed the identical logic, so it was promoted to `auth/presentation/providers/` — the same "promote once a second feature needs it" judgment call this codebase already applied to `AuthErrorBanner`'s message-formatting logic (factored out to `core/error/failure_message.dart` this phase, for the same reason).
- **`RecurringGiftCancelViewModel` is family-keyed by `recurringGiftId`**, not a single global notifier — a list of recurring gifts must let one tile's cancel button show a loading state without freezing every other tile's button too.
- **`MainActivity` changed from `FlutterActivity` to `FlutterFragmentActivity`.** `flutter_stripe`'s `PaymentSheet` is backed by AndroidX Fragments on Android and requires a `FragmentActivity` host — a real, documented setup requirement discovered during live verification (see `BUGS_FIXED.md`), not a design choice made in the abstract.
- **A Stripe `Product` is created per recurring gift**, not reused from a shared catalog — Stripe's Subscriptions API only accepts an existing `product` id in `price_data` (unlike PaymentIntents, which allow inline `product_data`), and each recurring gift's product name carries its fund name for readability in the Stripe dashboard.

## New Supabase schema

`funds`, `gifts`, `recurring_gifts` — see `DATABASE_SCHEMA.md`. `gifts`/`recurring_gifts` have **no owner-write RLS policy at all**, only owner-read — every write happens through an Edge Function using the service_role key, so there is nothing for a client-side write policy to authorize.

## What's different about this phase's verification

Every prior phase's "live verification" meant confirming data renders correctly against a real backend. This phase went further: **a real Stripe test-mode payment was completed on the connected device**, and the resulting `gifts` row was confirmed transitioning from `pending` to `succeeded` via the real webhook (not the app's own success message) by direct database inspection. A recurring gift was created and its Stripe `Subscription` confirmed active in the database, then canceled through the app's own UI and confirmed `canceled` server-side. Three real bugs were found and fixed in the process — see `BUGS_FIXED.md`.
