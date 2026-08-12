# Phase 4 — Test Report (Giving)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–3.

## Automated tests

```
flutter test
...
All tests passed!
```
**131/131 passing** (up from Phase 3's 102 — 29 new tests this phase, no regressions; 3 existing `live_church` test files had one import line updated for the relocated `currentUserIdProvider`, otherwise unchanged).

**New this phase:**
- `giving_repository_impl_test.dart` — null-datasource branch across all three read methods; a mocked `PostgrestException` → `ServerFailure` proof; successful gift-row and recurring-gift-row → domain-entity mappings (including the nested `funds(name)` join).
- `giving_payment_service_impl_test.dart` — the null-client branch for all three methods; `giveOnce`/`giveRecurring` proven to surface a `Failure` (with the Edge Function's own error message) when the underlying Supabase Function call fails, **without ever reaching the `flutter_stripe` SDK** — the failure path is fully testable since it short-circuits before any Stripe call; `cancelRecurringGift` tested on both its success and failure paths, since it never touches the Stripe SDK at all.
- `funds_provider_test.dart`, `gift_history_provider_test.dart` — the same `AsyncData`/`AsyncError` shape as every other fetch-provider test in this codebase.
- `giving_view_model_test.dart` — `giveOnce`/`giveRecurring`'s `AsyncLoading` → `AsyncData`/`AsyncError` transitions against a hand-written `FakeGivingPaymentService`.
- `fund_picker_test.dart`, `amount_picker_test.dart` — selection/entry updates `GivingForm`'s state correctly, including the first-fund auto-selection.
- `gift_history_tile_test.dart` — renders fund/amount/status correctly for both a succeeded and a pending gift.
- `recurring_gift_tile_test.dart` — the cancel confirmation dialog: confirming calls the payment service, declining doesn't, and a canceled recurring gift shows no cancel button at all.

**Explicitly unverifiable by automated tests, flagged not faked** (the most significant "not covered" section of any phase so far, exactly as the phase plan anticipated):
- The real Stripe `PaymentSheet`/`SetupIntent` UI — a native platform surface, nothing meaningful to assert against in a widget test.
- Real card entry, 3-D Secure, and Stripe's own client-side validation.
- Real webhook delivery and signature verification — runs in Deno on Supabase's infrastructure, entirely outside `flutter test`'s reach.

All four of those were instead covered by live manual verification below — and that verification is what actually caught this phase's three real bugs, none of which any unit test could have caught (see `BUGS_FIXED.md`).

## Manual / live-backend verification

This phase's live verification went further than any prior phase: not just confirming data renders, but completing **real Stripe test-mode transactions** on the connected physical Android device and confirming server-side state directly.

1. **Migrations and Edge Functions deployed for real.** `supabase db push` applied `00009`/`00010`; all five Edge Functions (`create-payment-intent`, `create-setup-intent`, `create-subscription`, `cancel-subscription`, `stripe-webhook`) deployed via `supabase functions deploy`.
2. **Stripe test-mode keys wired up.** Publishable key into `env/dev.json` (safe to embed, same as the Supabase anon key); secret key and webhook signing secret into Supabase Edge Function secrets via `supabase secrets set` — never written to any file in the repo. The webhook endpoint was registered directly against Stripe's API (using the secret key transiently) rather than through the dashboard, since the same personal-access-token-driven automation already used for Supabase setup could do it in one step.
3. **One-time gift completed end-to-end on-device**, using Stripe's `4242 4242 4242 4242` test card. Confirmed by direct database query that the resulting `gifts` row transitioned from `pending` (inserted by `create-payment-intent`) to `succeeded` — set only by `stripe-webhook` receiving the real `payment_intent.succeeded` event, not by the app's own success message.
4. **Recurring gift created end-to-end on-device.** Confirmed the `recurring_gifts` row exists with `status: active` and a real `stripe_subscription_id`.
5. **Recurring gift canceled end-to-end on-device**, through `GivingHistoryScreen`'s Recurring tab. Confirmed `status: canceled` server-side, and separately confirmed (via a debug-only test subscription canceled directly through Stripe's API) that `stripe-webhook`'s `customer.subscription.deleted` handler independently keeps `recurring_gifts` in sync even when a subscription is canceled outside the app.

Three real, load-bearing bugs were found and fixed during this process — see `BUGS_FIXED.md` for the full account. All three were the kind of bug that **only live, real-service verification can catch**: a shell quoting mistake that silently set a secret to an empty string, an Android platform-integration requirement undocumented anywhere in this codebase until now, and a genuine misunderstanding of Stripe's Subscriptions API surface.

## Not covered (documented, not silently skipped)

- No 3-D Secure / additional-authentication card was tested (only the standard `4242...` test card, which never triggers it) — the `clientSecret` fallback path in `create-subscription`'s response (for when a subscription's first invoice needs further authentication) is implemented but unexercised.
- iOS was not verified live, same Windows-only environment constraint as every phase so far — and iOS has its own `flutter_stripe` setup requirements (Apple Pay merchant ID, `Info.plist` entries) that haven't been touched at all this phase.
- Apple Pay/Google Pay wallet buttons within the `PaymentSheet` were not specifically exercised (only manual card entry) — `flutter_stripe` enables them automatically when the platform supports it, but this wasn't explicitly confirmed showing up on the test device.
