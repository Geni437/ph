import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../core/theming/theme_mode_provider.dart';
import '../core/widgets/connectivity_banner.dart';
import 'routing/desktop_admin_router.dart';
import 'theme/desktop_theme.dart';

/// The Windows desktop admin app's root widget. Mounted instead of
/// `AwakenAdminApp` (see `admin_app.dart`) when running on
/// `TargetPlatform.windows` — same auth/business logic underneath via the
/// shared providers, but its own router and a desktop-shaped shell instead
/// of stretching the mobile screens.
class DesktopAdminApp extends ConsumerWidget {
  const DesktopAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(desktopAdminRouterProvider);
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp.router(
      title: AppConfig.adminAppName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: DesktopTheme.light,
      darkTheme: DesktopTheme.dark,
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
