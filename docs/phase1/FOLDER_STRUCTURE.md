# Phase 1 — Folder Structure

```
PH/
├── pubspec.yaml, analysis_options.yaml, .gitignore, README.md
├── env/dev.json.example              # SUPABASE_URL / SUPABASE_ANON_KEY keys, fake values
├── android/, ios/                    # includes the password-reset deep-link platform config
├── lib/
│   ├── main.dart                     # ProviderScope + bootstrap
│   ├── app.dart                      # MaterialApp.router root widget; wires the connectivity
│   │                                  # banner and starts the deep-link handler
│   ├── core/
│   │   ├── config/
│   │   │   ├── env.dart                      # typed --dart-define-from-file reader
│   │   │   └── app_config.dart               # app name/version + password-reset redirect URL
│   │   ├── theming/                          # palette, type scale, spacing/radii/elevation
│   │   │   ├── app_colors.dart, app_color_scheme.dart, app_typography.dart
│   │   │   ├── app_spacing.dart, app_radii.dart, app_elevation.dart
│   │   │   ├── app_theme.dart, theme_mode_provider.dart
│   │   ├── routing/
│   │   │   ├── app_router.dart               # routes + auth-aware redirect
│   │   │   ├── app_routes.dart               # path constants (incl. auth routes)
│   │   │   ├── go_router_refresh_stream.dart # Stream<T> -> ChangeNotifier adapter, tracks latest value
│   │   │   └── deep_link_handler.dart        # catches kingdomplatform://reset-callback
│   │   ├── network/
│   │   │   ├── dio_client.dart, network_interceptors.dart
│   │   │   ├── supabase_client_provider.dart # guarded Supabase init/client providers
│   │   │   └── connectivity_provider.dart    # isOnline stream (connectivity_plus)
│   │   ├── error/          failure.dart, result.dart, exception_mapper.dart
│   │   ├── logging/        app_logger.dart
│   │   ├── constants/      app_constants.dart
│   │   ├── di/             providers.dart              # barrel re-export only
│   │   └── widgets/
│   │       ├── premium_card.dart, premium_button.dart, premium_app_bar.dart
│   │       ├── premium_text_field.dart                 # new: base reusable input
│   │       ├── connectivity_banner.dart                # new: offline banner
│   │       └── responsive_layout_builder.dart
│   └── features/
│       ├── splash/                   # reference Clean-Architecture template
│       │   ├── presentation/{screens,widgets,providers}/...
│       │   ├── domain/{entities,repositories}/...
│       │   └── data/{repositories,datasources}/...
│       └── auth/                     # NEW — full authentication feature
│           ├── domain/
│           │   ├── entities/
│           │   │   ├── app_user.dart          # domain user entity (not `AuthUser` — collides
│           │   │   │                          # with supabase_flutter's own AuthUser class)
│           │   │   └── auth_status.dart       # unknown / authenticated / unauthenticated
│           │   └── repositories/
│           │       └── auth_repository.dart
│           ├── data/
│           │   ├── datasources/auth_remote_datasource.dart
│           │   ├── models/auth_user_mapper.dart
│           │   └── repositories/auth_repository_impl.dart   # + colocated provider
│           └── presentation/
│               ├── providers/
│               │   ├── auth_state_provider.dart              # authStateChanges stream provider
│               │   ├── login_view_model_provider.dart
│               │   ├── register_view_model_provider.dart
│               │   ├── forgot_password_view_model_provider.dart
│               │   └── reset_password_view_model_provider.dart
│               ├── utils/auth_validators.dart                # shared email/password validators
│               ├── widgets/
│               │   ├── auth_scaffold.dart                    # shared gradient + glass card shell
│               │   └── auth_error_banner.dart                # Failure -> human-readable text
│               └── screens/
│                   ├── login_screen.dart
│                   ├── register_screen.dart
│                   ├── forgot_password_screen.dart
│                   └── reset_password_screen.dart            # deep-link landing screen
├── supabase/
│   ├── config.toml
│   └── migrations/
│       ├── 00001_create_profiles.sql
│       ├── 00002_profiles_updated_at_trigger.sql
│       ├── 00003_profiles_rls_policies.sql
│       └── 00004_handle_new_user_trigger.sql   # NEW — auto-provisions profiles on signup
├── test/                              # mirrors lib/, see TEST_REPORT.md
└── docs/phase1/
    ├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md   # this expanded phase
    ├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
    └── BUILD_SUMMARY.md              # from the original (narrower) Phase 1 scope
```

Nothing from the original foundation was restructured — every addition above is either a new file inside `core/` or the entirety of the new `features/auth/` tree, plus one new Supabase migration and one small addition to `features/splash/presentation/screens/splash_screen.dart` (a sign-out button, so the login → splash → logout → login loop is testable end-to-end).
