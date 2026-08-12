# Phase 4 — Folder Structure

Only new/changed paths shown — everything from Phases 1–3 is unchanged except `app.dart`, `app_router.dart`/`app_routes.dart`, `church_hub`'s `QuickActionsRow`, `core/error/exception_mapper.dart`/a new `failure_message.dart`, `live_church`'s two providers that imported the relocated `currentUserIdProvider`, and the Android `MainActivity.kt`.

```
lib/
├── app.dart                                      # + stripeInitializerProvider watched at startup
├── core/
│   ├── config/env.dart                           # + stripePublishableKey / isStripeConfigured
│   ├── network/stripe_initializer_provider.dart   # NEW — configures Stripe SDK once, mirrors SupabaseInitializer
│   ├── error/
│   │   ├── exception_mapper.dart                 # + FunctionException -> Failure.server mapping
│   │   └── failure_message.dart                  # NEW — shared Failure -> String, factored out of AuthErrorBanner
│   └── routing/
│       ├── app_router.dart                       # + /giving, /giving/history
│       └── app_routes.dart                        # + giving, givingHistory
├── features/
│   ├── auth/presentation/providers/
│   │   └── current_user_id_provider.dart          # MOVED here from live_church (now shared by 2 features)
│   ├── church_hub/presentation/widgets/
│   │   └── quick_actions_row.dart                 # "Give" tile wired to /giving
│   ├── live_church/presentation/providers/
│   │   ├── bookmarked_sermons_provider.dart       # import updated to auth's current_user_id_provider
│   │   └── playback_history_provider.dart         # import updated to auth's current_user_id_provider
│   └── giving/                                    # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── fund.dart
│       │   │   ├── gift.dart                       # Gift + GiftStatus
│       │   │   └── recurring_gift.dart             # RecurringGift + GivingInterval + RecurringGiftStatus
│       │   └── repositories/
│       │       ├── giving_repository.dart
│       │       └── giving_payment_service.dart     # deliberately separate — see ARCHITECTURE_SUMMARY.md
│       ├── data/
│       │   ├── datasources/giving_remote_datasource.dart
│       │   └── repositories/
│       │       ├── giving_repository_impl.dart     # + colocated provider
│       │       └── giving_payment_service_impl.dart # supabase.functions.invoke + flutter_stripe
│       └── presentation/
│           ├── state/
│           │   └── giving_form_state.dart          # GivingFormState + GivingFrequency
│           ├── providers/
│           │   ├── funds_provider.dart
│           │   ├── gift_history_provider.dart
│           │   ├── recurring_gifts_provider.dart
│           │   ├── giving_form_provider.dart        # GivingForm notifier
│           │   ├── giving_view_model.dart           # giveOnce / giveRecurring
│           │   └── recurring_gift_cancel_view_model.dart  # family by recurringGiftId
│           ├── utils/
│           │   ├── currency_formatting.dart
│           │   └── date_formatting.dart
│           ├── widgets/
│           │   ├── fund_picker.dart
│           │   ├── amount_picker.dart
│           │   ├── giving_frequency_toggle.dart
│           │   ├── gift_history_tile.dart
│           │   └── recurring_gift_tile.dart
│           └── screens/
│               ├── giving_screen.dart
│               └── giving_history_screen.dart
└── core/widgets/max_width_center.dart              # (Phase 3) reused as-is, no changes

android/app/src/main/kotlin/.../MainActivity.kt      # FlutterActivity -> FlutterFragmentActivity
                                                      # (flutter_stripe's PaymentSheet needs a FragmentActivity host)

supabase/
├── migrations/
│   ├── 00001–00008                                 # unchanged (Phases 1–3)
│   ├── 00009_create_giving_tables.sql               # NEW
│   └── 00010_giving_rls_policies.sql                # NEW
└── functions/                                       # NEW — first Edge Functions in this project
    ├── README.md                                    # secrets + deploy + webhook registration notes
    ├── _shared/
    │   ├── response.ts                               # jsonResponse / errorResponse helpers
    │   ├── supabase_admin.ts                         # service_role client + getAuthenticatedUser
    │   └── stripe_client.ts                          # Stripe client factory
    ├── create-payment-intent/index.ts                # one-time gift
    ├── create-setup-intent/index.ts                  # recurring gift, step 1
    ├── create-subscription/index.ts                  # recurring gift, step 2
    ├── cancel-subscription/index.ts
    └── stripe-webhook/index.ts                       # verify_jwt = false in config.toml

test/
├── features/giving/                                 # NEW — mirrors lib/features/giving
│   ├── fakes/ (fake_giving_repository.dart, fake_giving_payment_service.dart)
│   ├── data/repositories/ (giving_repository_impl_test.dart, giving_payment_service_impl_test.dart)
│   └── presentation/
│       ├── providers/ (funds, gift_history, giving_view_model)
│       └── widgets/ (fund_picker, amount_picker, gift_history_tile, recurring_gift_tile)
└── features/live_church/…                           # 3 test files' imports updated for the moved provider

docs/phase4/                                          # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
