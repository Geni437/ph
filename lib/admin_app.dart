import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/routing/admin_deep_link_handler.dart';
import 'core/routing/admin_router.dart';
import 'core/theming/app_theme.dart';
import 'core/theming/theme_mode_provider.dart';
import 'core/widgets/connectivity_banner.dart';
import 'desktop_admin/desktop_admin_app.dart';

/// The admin app's root widget — a separate installable app from
/// `KingdomPlatformApp` (same codebase, second build flavor; see
/// `lib/main_admin.dart` and `android/app/build.gradle.kts`). Reuses the
/// same theme, but has its own `AdminDeepLinkHandler` (admins use
/// "forgot password" too, but must navigate `adminRouterProvider`, not
/// the member app's router) and no Stripe initializer or
/// `MiniAudioPlayerBar` — neither payments nor sermon playback are part
/// of admin work.
class AwakenAdminApp extends ConsumerWidget {
  const AwakenAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (defaultTargetPlatform == TargetPlatform.windows) {
      return const DesktopAdminApp();
    }

    final GoRouter router = ref.watch(adminRouterProvider);
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);
    ref.watch(adminDeepLinkHandlerProvider);

    return MaterialApp.router(
      title: AppConfig.adminAppName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      builder: (context, child) => Column(
        children: [
          const ConnectivityBanner(),
          Expanded(child: child ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}
