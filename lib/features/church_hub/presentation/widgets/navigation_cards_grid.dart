import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import 'dashboard_tile.dart';

/// Every tile is wired to a real destination.
class NavigationCardsGrid extends StatelessWidget {
  const NavigationCardsGrid({super.key});

  static const List<(IconData, String, String?)> _sections = [
    (Icons.play_circle_outline, 'Sermons', AppRoutes.sermons),
    (Icons.calendar_month_outlined, 'Events', AppRoutes.events),
    (Icons.groups_outlined, 'Ministries', AppRoutes.ministries),
    (Icons.volunteer_activism_outlined, 'Prayer Requests', AppRoutes.prayerRequests),
    (Icons.favorite_border, 'Prayer Wall', AppRoutes.prayerWall),
    (Icons.self_improvement_outlined, 'Growth Tracker', AppRoutes.growthTracker),
    (Icons.nightlight_outlined, 'Dream Journal', AppRoutes.dreamJournal),
    (Icons.auto_stories_outlined, 'Testimonies', AppRoutes.testimonies),
    (Icons.menu_book_outlined, 'Bible Study', AppRoutes.bibleStudy),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _sections.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1.6,
      ),
      itemBuilder: (context, index) {
        final (icon, label, route) = _sections[index];
        return DashboardTile(
          icon: icon,
          label: label,
          onTap: route == null ? null : () => context.push(route),
        );
      },
    );
  }
}
