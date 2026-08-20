import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import 'dashboard_tile.dart';

/// Home's 3x2 quick-access grid, per the 2026-08-17 design-token
/// handoff — replaces the old 4-tile `QuickActionsRow`. Every tile has
/// a real destination.
class QuickAccessGrid extends StatelessWidget {
  const QuickAccessGrid({super.key});

  static const List<(IconData, String, String)> _tiles = [
    (Icons.favorite_outline, 'Prayer Wall', AppRoutes.prayerWall),
    (Icons.nightlight_outlined, 'Dream Journal', AppRoutes.dreamJournal),
    (Icons.auto_stories_outlined, 'Testimonies', AppRoutes.testimonies),
    (Icons.auto_awesome_outlined, 'Prophetic Word', AppRoutes.propheticWord),
    (Icons.play_circle_outline, 'Sermons', AppRoutes.sermons),
    (Icons.notifications_outlined, 'Notifications', AppRoutes.notifications),
    (Icons.video_call_outlined, 'Live Calls', AppRoutes.liveCalls),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final (icon, label, route) = _tiles[index];
        return DashboardTile(
          icon: icon,
          label: label,
          compact: true,
          onTap: () => context.push(route),
        );
      },
    );
  }
}
