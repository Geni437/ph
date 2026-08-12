import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/network/stripe_initializer_provider.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/routing/deep_link_handler.dart';
import 'core/theming/app_theme.dart';
import 'core/theming/theme_mode_provider.dart';
import 'core/widgets/connectivity_banner.dart';
import 'features/live_church/presentation/providers/audio_player_view_model.dart';
import 'features/live_church/presentation/widgets/mini_audio_player_bar.dart';

class KingdomPlatformApp extends ConsumerWidget {
  const KingdomPlatformApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);
    // Watched-but-unused: starts the deep-link listener and configures the
    // Stripe SDK once at startup, keeping both alive for the app's lifetime.
    ref
      ..watch(deepLinkHandlerProvider)
      ..watch(stripeInitializerProvider);

    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      builder: (context, child) => Column(
        children: [
          const ConnectivityBanner(),
          Expanded(child: child ?? const SizedBox.shrink()),
          MiniAudioPlayerBar(
            onTap: () {
              final sermon = ref.read(audioPlayerViewModelProvider).sermon;
              if (sermon != null) {
                unawaited(router.push(AppRoutes.sermonDetail(sermon.id)));
              }
            },
          ),
        ],
      ),
    );
  }
}
