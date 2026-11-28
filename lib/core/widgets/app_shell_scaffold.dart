import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../features/live_church/presentation/providers/audio_player_view_model.dart';
import '../../features/live_church/presentation/widgets/mini_audio_player_bar.dart';
import '../routing/app_routes.dart';
import 'premium_bottom_nav_bar.dart';

/// Hosts the five bottom-nav branches' `StatefulNavigationShell`, the
/// persistent bottom tab bar, and the mini audio player — composed here
/// rather than in `app.dart` so the mini player only shows once a user
/// is inside the authenticated tab shell, never over the auth screens.
///
/// Tab set per design-handoff/DESIGN_SPEC.md §2: Home, Messages, Bible,
/// Plans, Give — account access lives behind a header icon on Home
/// instead of its own tab.
class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const List<PremiumNavItem> _items = [
    PremiumNavItem(
      icon: LucideIcons.house,
      activeIcon: LucideIcons.house,
      label: 'Home',
    ),
    PremiumNavItem(
      icon: LucideIcons.monitorPlay,
      activeIcon: LucideIcons.monitorPlay,
      label: 'Messages',
    ),
    PremiumNavItem(
      icon: LucideIcons.bookOpen,
      activeIcon: LucideIcons.bookOpen,
      label: 'Bible',
    ),
    PremiumNavItem(
      icon: LucideIcons.calendarCheck,
      activeIcon: LucideIcons.calendarCheck,
      label: 'Plans',
    ),
    PremiumNavItem(
      icon: LucideIcons.heart,
      activeIcon: LucideIcons.heart,
      label: 'Give',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniAudioPlayerBar(
            onTap: () {
              final sermon = ref.read(audioPlayerViewModelProvider).sermon;
              if (sermon != null) {
                unawaited(context.push(AppRoutes.sermonDetail(sermon.id)));
              }
            },
          ),
          PremiumBottomNavBar(
            items: _items,
            currentIndex: navigationShell.currentIndex,
            onTap: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
          ),
        ],
      ),
    );
  }
}
