import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import 'dashboard_tile.dart';

/// The More tab's grid — every section that isn't one of the four other
/// bottom-nav tabs (Home, Sermons, Events, Profile). Giving is pinned
/// first: it's reached one tap from here or from Home's quick actions,
/// deliberately not a tab of its own since it's an episodic action
/// rather than a section members browse repeatedly.
class NavigationCardsGrid extends StatelessWidget {
  const NavigationCardsGrid({super.key});

  static const List<(IconData, String, String?)> _sections = [
    (Icons.volunteer_activism_outlined, 'Giving', AppRoutes.giving),
    (Icons.groups_outlined, 'Ministries', AppRoutes.ministries),
    (Icons.favorite_border, 'Prayer Requests', AppRoutes.prayerRequests),
    (Icons.forum_outlined, 'Prayer Wall', AppRoutes.prayerWall),
    (
      Icons.self_improvement_outlined,
      'Growth Tracker',
      AppRoutes.growthTracker,
    ),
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
