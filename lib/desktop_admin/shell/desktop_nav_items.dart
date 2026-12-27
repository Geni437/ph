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
    this.section,
  });

  /// The sidebar group heading this item starts (set on the first item of
  /// each group only).
  final String? section;

  final String label;
  final IconData icon;
  final String? route;
  final List<DesktopNavItem> children;

  bool get isGroup => children.isNotEmpty;
}

final List<DesktopNavItem> desktopNavItems = [
  const DesktopNavItem(
    label: 'Dashboard',
    section: 'Overview',
    icon: Icons.space_dashboard_outlined,
    route: AdminRoutes.home,
  ),
  const DesktopNavItem(
    section: 'Broadcast',
    label: 'Studio',
    icon: Icons.videocam_outlined,
    route: AdminRoutes.studio,
  ),
  const DesktopNavItem(
    label: 'Live TV & 24/7',
    icon: Icons.live_tv_outlined,
    route: AdminRoutes.liveStream,
  ),
  const DesktopNavItem(
    label: 'Programme guide',
    icon: Icons.view_timeline_outlined,
    route: AdminRoutes.guide,
  ),
  const DesktopNavItem(
    label: 'Radio',
    icon: Icons.radio_outlined,
    route: AdminRoutes.radio,
  ),
  const DesktopNavItem(
    section: 'Content',
    label: 'Sermons & Messages',
    icon: Icons.mic_outlined,
    route: AdminRoutes.sermons,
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
    label: 'Taxonomy',
    icon: Icons.category_outlined,
    route: AdminRoutes.taxonomy,
  ),
  const DesktopNavItem(
    section: 'Community',
    label: 'Prayer',
    icon: Icons.self_improvement_outlined,
    route: AdminRoutes.prayer,
  ),
  const DesktopNavItem(
    label: 'Events',
    icon: Icons.event_outlined,
    route: AdminRoutes.events,
  ),
  const DesktopNavItem(
    label: 'Testimonies',
    icon: Icons.auto_awesome_outlined,
    route: AdminRoutes.testimonies,
  ),
  const DesktopNavItem(
    label: 'Prayer Watch',
    icon: Icons.nights_stay_outlined,
    route: AdminRoutes.prayerWatch,
  ),
  const DesktopNavItem(
    section: 'People & giving',
    label: 'Users',
    icon: Icons.people_outline,
    route: AdminRoutes.users,
  ),
  const DesktopNavItem(
    label: 'Giving',
    icon: Icons.volunteer_activism_outlined,
    route: AdminRoutes.giving,
  ),
  const DesktopNavItem(
    label: 'Reports',
    icon: Icons.bar_chart_outlined,
    route: AdminRoutes.reports,
  ),
  const DesktopNavItem(
    section: 'System',
    label: 'Settings',
    icon: Icons.settings_outlined,
    route: AdminRoutes.settings,
  ),
];
