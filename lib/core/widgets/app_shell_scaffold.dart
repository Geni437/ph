import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../features/giving/presentation/providers/giving_purchase_controller.dart';
import '../../features/live_church/presentation/providers/audio_player_view_model.dart';
import '../../features/live_church/presentation/widgets/mini_audio_player_bar.dart';
import '../../features/radio/presentation/widgets/radio_widgets.dart';
import '../routing/app_routes.dart';
import 'brand_art.dart';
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
  const AppShellScaffold({
    required this.navigationShell,
    this.location = '',
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  /// The current route path; Live Service turned sideways is full-screen
  /// video, so the tab bar steps aside there.
  final String location;

  static const List<PremiumNavItem> _items = [
    PremiumNavItem(
      icon: LucideIcons.house,
      activeIcon: LucideIcons.house,
      label: 'Home',
      brand: BrandIcon.church,
    ),
    PremiumNavItem(
      icon: LucideIcons.monitorPlay,
      activeIcon: LucideIcons.monitorPlay,
      label: 'Messages',
      brand: BrandIcon.messages,
    ),
    PremiumNavItem(
      icon: LucideIcons.bookOpen,
      activeIcon: LucideIcons.bookOpen,
      label: 'Bible',
      brand: BrandIcon.bible,
    ),
    PremiumNavItem(
      icon: LucideIcons.calendarCheck,
      activeIcon: LucideIcons.calendarCheck,
      label: 'Plans',
      brand: BrandIcon.studyPlan,
    ),
    PremiumNavItem(
      icon: LucideIcons.heart,
      activeIcon: LucideIcons.heart,
      label: 'Give',
      brand: BrandIcon.giving,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps giving alive while signed in: it confirms any gift Google
    // charged that the server hasn't recorded yet (on start and sign-in).
    ref.listen(givingPurchaseControllerProvider, (_, _) {});
    // A solid strip in the page colour behind the status bar, so scrolling
    // content never runs under the clock; the tab screens below lay out
    // from just under it.
    final double topInset = MediaQuery.paddingOf(context).top;
    final bool fullScreenVideo =
        location == AppRoutes.live &&
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: navigationShell,
        ),
      ),
      bottomNavigationBar: fullScreenVideo
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const RadioMiniBar(),
                MiniAudioPlayerBar(
                  onTap: () {
                    final sermon = ref
                        .read(audioPlayerViewModelProvider)
                        .sermon;
                    if (sermon != null) {
                      unawaited(
                        context.push(AppRoutes.sermonDetail(sermon.id)),
                      );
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
