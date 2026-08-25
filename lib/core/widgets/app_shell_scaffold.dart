import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/live_church/presentation/providers/audio_player_view_model.dart';
import '../../features/live_church/presentation/widgets/mini_audio_player_bar.dart';
import '../routing/app_routes.dart';
import 'premium_bottom_nav_bar.dart';

/// Hosts the six bottom-nav branches' `StatefulNavigationShell`, the
/// persistent bottom tab bar, and the mini audio player — composed here
/// rather than in `app.dart` so the mini player only shows once a user
/// is inside the authenticated tab shell, never over the auth screens.
class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const List<PremiumNavItem> _items = [
    PremiumNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    PremiumNavItem(
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
      label: 'Study',
    ),
    PremiumNavItem(
      icon: Icons.event_outlined,
      activeIcon: Icons.event_rounded,
      label: 'Events',
    ),
    PremiumNavItem(
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
      label: 'Community',
    ),
    PremiumNavItem(
      icon: Icons.favorite_outline,
      activeIcon: Icons.favorite_rounded,
      label: 'Give',
    ),
    PremiumNavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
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
