import 'package:flutter/material.dart';

import '../../core/routing/admin_routes.dart';

/// One entry in the desktop sidebar. A group (non-null [children], null
/// [route]) renders as an expandable section; a leaf navigates on tap.
class DesktopNavItem {
  // A leaf sets `route`; a group sets `children`; never both — enforced by
  // construction below rather than a runtime assert, since `.isEmpty` on a
  // `List<DesktopNavItem>` isn't a constant expression.
  const DesktopNavItem({
    required this.label,
    required this.icon,
    this.route,
    this.children = const [],
  });

  final String label;
  final IconData icon;
  final String? route;
  final List<DesktopNavItem> children;

  bool get isGroup => children.isNotEmpty;
}

final List<DesktopNavItem> desktopNavItems = [
  const DesktopNavItem(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    route: AdminRoutes.home,
  ),
  const DesktopNavItem(
    label: 'Sermons & Messages',
    icon: Icons.mic_outlined,
    route: AdminRoutes.sermons,
  ),
  const DesktopNavItem(
    label: 'Live TV',
    icon: Icons.live_tv_outlined,
    route: AdminRoutes.liveStream,
  ),
  const DesktopNavItem(
    label: 'Studio',
    icon: Icons.videocam_outlined,
    route: AdminRoutes.studio,
  ),
  const DesktopNavItem(
    label: 'Bible Study',
    icon: Icons.menu_book_outlined,
    route: AdminRoutes.bibleStudy,
  ),
  const DesktopNavItem(
    label: 'Prophetic Seed',
    icon: Icons.spa_outlined,
    route: AdminRoutes.propheticSeed,
  ),
  const DesktopNavItem(
    label: 'Giving',
    icon: Icons.volunteer_activism_outlined,
    route: AdminRoutes.giving,
  ),
  const DesktopNavItem(
    label: 'Users',
    icon: Icons.people_outline,
    route: AdminRoutes.users,
  ),
  const DesktopNavItem(
    label: 'Taxonomy',
    icon: Icons.category_outlined,
    route: AdminRoutes.taxonomy,
  ),
  const DesktopNavItem(
    label: 'Reports',
    icon: Icons.bar_chart_outlined,
    route: AdminRoutes.reports,
  ),
  const DesktopNavItem(
    label: 'Settings',
    icon: Icons.settings_outlined,
    route: AdminRoutes.settings,
  ),
];
