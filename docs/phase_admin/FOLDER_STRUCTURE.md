# Admin Dashboard — Folder Structure

Only new/changed paths shown.

```
lib/
├── main_admin.dart                                     # NEW — admin flavor's entry point
├── admin_app.dart                                       # NEW — AwakenAdminApp root widget
├── core/
│   ├── config/app_config.dart                          # + adminAppName
│   └── routing/
│       ├── admin_routes.dart                            # NEW
│       ├── admin_router.dart                            # NEW
│       └── admin_deep_link_handler.dart                # NEW — admin's own copy, navigates
│                                                          #   adminRouterProvider (see BUGS_FIXED.md)
├── features/
│   ├── admin_console/                                   # NEW
│   │   ├── domain/
│   │   │   ├── catalog_table_spec.dart                 # CatalogFieldType/CatalogFieldSpec/
│   │   │   │                                             #   CatalogTableSpec + adminCatalogTables registry
│   │   │   └── repositories/admin_catalog_repository.dart
│   │   ├── data/
│   │   │   ├── datasources/admin_catalog_remote_datasource.dart
│   │   │   └── repositories/admin_catalog_repository_impl.dart   # + colocated provider
│   │   └── presentation/
│   │       ├── providers/
│   │       │   ├── catalog_rows_provider.dart          # family by CatalogTableSpec
│   │       │   ├── catalog_form_view_model.dart        # family by CatalogTableSpec
│   │       │   └── catalog_delete_view_model.dart      # family by (CatalogTableSpec, id)
│   │       ├── widgets/admin_catalog_form.dart          # the field-type dispatch; owns field state
│   │       └── screens/
│   │           ├── admin_home_screen.dart               # the hub + the access gate
│   │           ├── admin_catalog_list_screen.dart        # generic, reused for all 8 tables
│   │           ├── admin_catalog_form_screen.dart        # thin wrapper around admin_catalog_form.dart
│   │           └── admin_giving_overview_screen.dart     # NEW — read-only gifts/recurring gifts
│   └── giving/
│       ├── domain/
│       │   ├── entities/admin_gift.dart                 # NEW
│       │   ├── entities/admin_recurring_gift.dart        # NEW
│       │   └── repositories/giving_repository.dart      # + getAllGifts()/getAllRecurringGifts()
│       ├── data/
│       │   ├── datasources/giving_remote_datasource.dart # + getAllGiftRows()/getAllRecurringGiftRows()
│       │   └── repositories/giving_repository_impl.dart  # + admin row mappers
│       └── presentation/providers/
│           ├── all_gifts_provider.dart                   # NEW
│           └── all_recurring_gifts_provider.dart         # NEW

android/app/
├── build.gradle.kts                                     # + flavorDimensions "app", productFlavors
│                                                          #   (member, admin — admin gets .admin suffix)
└── src/
    ├── member/res/values/strings.xml                    # NEW — app_name = "Awaken City Church"
    ├── admin/res/values/strings.xml                      # NEW — app_name = "Awaken Admin"
    └── main/AndroidManifest.xml                           # android:label -> "@string/app_name"

supabase/migrations/
├── 00001–00028                                            # unchanged (Phases 1–14)
└── 00029_gifts_admin_read.sql                             # NEW — gifts_admin_select,
                                                             #   recurring_gifts_admin_select

test/features/
├── admin_console/                                          # NEW — mirrors lib/features/admin_console
│   ├── fakes/fake_admin_catalog_repository.dart           # testPlainSpec + testFullSpec (every
│   │                                                        #   field type incl. foreignKey)
│   ├── data/repositories/admin_catalog_repository_impl_test.dart
│   └── presentation/
│       ├── providers/ (catalog_rows_provider_test.dart, catalog_form_view_model_test.dart,
│       │               catalog_delete_view_model_test.dart)
│       ├── widgets/admin_catalog_form_test.dart
│       └── screens/ (admin_catalog_list_screen_test.dart, admin_home_screen_test.dart)
└── giving/
    ├── fakes/fake_giving_repository.dart                   # + testAdminGift/testAdminRecurringGift
    └── data/repositories/giving_repository_impl_test.dart  # + 4 new tests

docs/phase_admin/                                            # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```

Every screen listed under "Review Queues" in `AdminHomeScreen` (`PrayerRequestsReviewScreen`, `DreamReviewScreen`, `TestimonyReviewScreen`, `PrayerWallScreen`, the Ministries trio) is reused directly from its existing Phase 6–11 feature folder — no new file, only a new route entry in `admin_router.dart`.
