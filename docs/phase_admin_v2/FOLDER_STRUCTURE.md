# Admin Dashboard v2 — Folder Structure

Only new/changed paths shown. `lib/features/admin_console/` is by far the largest single feature folder in the app after this build.

```
lib/
├── core/
│   ├── cache/local_cache_store.dart                     # NEW — LocalCacheStore + staleWhileRevalidate<T>
│   ├── routing/
│   │   ├── admin_routes.dart                            # + ~30 new route constants
│   │   ├── admin_router.dart                            # + ~30 new GoRoutes, + role-check redirect (BUGS_FIXED.md)
│   │   └── go_router_refresh_stream.dart                # + refresh() — lets the role redirect re-fire
│   │                                                      #   without a new auth-status stream event
│   └── widgets/
│       ├── admin_confirm_dialog.dart                    # NEW — showAdminConfirmDialog(...)
│       ├── premium_date_time_field.dart                 # NEW
│       ├── premium_image_url_field.dart                 # NEW — CachedNetworkImage-backed preview
│       └── premium_youtube_field.dart                   # NEW
│
├── features/
│   ├── admin_console/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── admin_user.dart                      # NEW — Users screen row shape
│   │   │   │   ├── app_notification.dart                 # NEW
│   │   │   │   └── church_settings.dart                  # NEW — singleton row
│   │   │   ├── repositories/
│   │   │   │   ├── admin_overview_repository.dart        # NEW — total/new user counts
│   │   │   │   ├── admin_users_repository.dart            # NEW
│   │   │   │   ├── church_settings_repository.dart        # NEW
│   │   │   │   └── notifications_repository.dart          # NEW
│   │   │   └── catalog_table_spec.dart                    # bibleStudyCourses/Lessons + funds specs
│   │   │                                                    #   removed as each got a dedicated screen
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── admin_overview_remote_datasource.dart  # NEW — profiles count-only queries
│   │   │   │   ├── admin_users_remote_datasource.dart      # NEW — calls admin-list-users Edge Function
│   │   │   │   ├── church_settings_remote_datasource.dart  # NEW
│   │   │   │   └── notifications_remote_datasource.dart    # NEW
│   │   │   └── repositories/ (4 new *_repository_impl.dart, colocated providers, mirroring the above)
│   │   └── presentation/
│   │       ├── providers/                                  # ~40 files: one admin_X_provider.dart
│   │       │                                                #   (list) + X_form_view_model.dart +
│   │       │                                                #   X_delete_view_model.dart per content
│   │       │                                                #   type, + admin_overview_provider.dart,
│   │       │                                                #   admin_users_provider.dart,
│   │       │                                                #   user_role_view_model.dart,
│   │       │                                                #   admin_notifications_provider.dart,
│   │       │                                                #   notification_form/delete_view_model.dart,
│   │       │                                                #   admin_church_settings_provider.dart,
│   │       │                                                #   church_settings_form_view_model.dart
│   │       ├── widgets/
│   │       │   ├── approval_queue_tiles.dart               # NEW — shared by Overview + Approvals screen
│   │       │   ├── church_info_card.dart                    # NEW — embedded singleton-row form
│   │       │   ├── live_stream_control_card.dart            # embedded singleton-row form (pre-existing pattern)
│   │       │   └── *_admin_form.dart                        # NEW — one per content type (12 total)
│   │       └── screens/
│   │           ├── admin_home_screen.dart                   # rewritten: flat hub -> Overview + Drawer
│   │           ├── admin_approvals_screen.dart               # NEW — sub-list, reuses approval_queue_tiles
│   │           ├── admin_settings_screen.dart                 # rewritten: + Church Info section
│   │           ├── users_admin_screen.dart                    # NEW
│   │           ├── notifications_admin_screen.dart            # NEW
│   │           ├── notification_admin_form_screen.dart        # NEW
│   │           ├── reports_admin_screen.dart                  # NEW — 3 fl_chart bar charts
│   │           ├── admin_giving_overview_screen.dart          # stateless -> stateful (3-tab, + Funds tab)
│   │           └── *_admin_screen.dart / *_admin_form_screen.dart  # NEW — one pair per content type
│   │
│   ├── bible_study/    # + admin CRUD (createCourse/updateCourse/deleteCourse/createLesson/...), + sortOrder
│   ├── church_hub/      # + admin CRUD on Announcements/DailyContent/PrayerFocus/ServiceTimes/LiveStreamStatus,
│   │                     #   + DailyContent.id, + ServiceTime.isActive/sortOrder,
│   │                     #   + staleWhileRevalidate on announcements/dailyVerse/dailyDeclaration/
│   │                     #     prayerFocus/upcomingEvents providers, + CachedNetworkImage x3 widgets
│   ├── events/          # + getAllEvents/createEvent/updateEvent/deleteEvent,
│   │                     #   + staleWhileRevalidate on events_provider.dart, + CachedNetworkImage x2
│   ├── giving/          # + Fund.isActive/sortOrder/goalAmountCents/campaignEndsAt (+ FundX.isCampaign),
│   │                     #   + getAllFunds/createFund/updateFund/deleteFund
│   ├── live_church/     # + Sermon.isFeatured, + createSermon/updateSermon/deleteSermon,
│   │                     #   + staleWhileRevalidate on sermons_provider.dart, + CachedNetworkImage x2
│   ├── ministries/      # + createMinistry/updateMinistry/deleteMinistry,
│   │                     #   + getPendingMembershipCount() (count-only, cross-ministry), + CachedNetworkImage x2
│   └── profile/         # (unchanged — currentProfileProvider now also drives the admin router's redirect)
│
├── main_admin.dart      # unchanged entry point, now routing to a Drawer-based shell instead of a flat hub
│
supabase/
├── functions/admin-list-users/index.ts                  # + pagination loop (BUGS_FIXED.md); pre-existing
│                                                           #   otherwise (built earlier this project)
└── migrations/
    ├── 00030_create_church_settings.sql                  # NEW — singleton row, seeded
    ├── 00031_church_settings_rls_policies.sql            # NEW — authenticated-read / admin-write
    ├── 00032_create_notifications.sql                    # NEW
    ├── 00033_notifications_rls_policies.sql               # NEW — due-and-role-scoped read / admin-write
    └── 00034_add_fund_campaign_fields.sql                 # NEW — goal_amount_cents, campaign_ends_at

test/
├── core/
│   ├── cache/local_cache_store_test.dart                  # NEW
│   └── routing/admin_router_test.dart                     # NEW — the role-redirect regression test
├── features/
│   ├── admin_console/                                      # NEW — ~90 test files mirroring lib/features/admin_console
│   │   ├── fakes/ (fake_admin_overview_repository.dart, fake_admin_users_repository.dart,
│   │   │            fake_church_settings_repository.dart)
│   │   ├── data/repositories/ (4 new *_repository_impl_test.dart)
│   │   └── presentation/ (providers/widgets/screens — one test file per new provider/widget/screen)
│   └── (bible_study, church_hub, events, giving, live_church, ministries)/
│       ├── fakes/*.dart                                    # + new fixtures/tracking fields per module
│       └── data/repositories/*_repository_impl_test.dart    # + tests for every new admin CRUD method
│
docs/phase_admin_v2/                                        # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```

Everything under "Content" in the Drawer (Sermons & Podcasts, Events, Announcements, Prophetic Word & Daily Content, Live Stream & Service Times, Ministries, Bible Study, Funds & Campaigns) follows the identical `*_admin_form.dart` + `*_admin_form_screen.dart` + `*_admin_screen.dart` + `*_form_view_model.dart` + `*_delete_view_model.dart` + `admin_*_provider.dart` file set — twelve near-identical groups of six files each, not individually enumerated above. See `ARCHITECTURE_SUMMARY.md` for why this shape was chosen and `KNOWN_ISSUES.md` for the duplication this produced.
