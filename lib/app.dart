import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/routing/app_router.dart';
import 'core/routing/deep_link_handler.dart';
import 'core/theming/app_theme.dart';
import 'core/theming/theme_mode_provider.dart';
import 'core/widgets/connectivity_banner.dart';
import 'features/bible_study/presentation/providers/verse_highlight_sync_provider.dart';

class KingdomPlatformApp extends ConsumerWidget {
  const KingdomPlatformApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);
    // Watched-but-unused: starts the deep-link listener once at startup,
    // keeping it alive for the app's lifetime — same reasoning for the
    // sync listener, which replays any offline highlight writes once
    // the connection returns.
    ref
      ..watch(deepLinkHandlerProvider)
      ..watch(verseHighlightSyncProvider);

    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      builder: (context, child) {
        // Edge-to-edge: a transparent status bar with icons that suit the
        // theme, and a system navigation bar matching the app's tab bar.
        final ThemeData theme = Theme.of(context);
        final bool dark = theme.brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: theme.colorScheme.surfaceContainer,
            systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            systemStatusBarContrastEnforced: false,
            systemNavigationBarContrastEnforced: false,
          ),
          child: ConnectivityBanner(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}
