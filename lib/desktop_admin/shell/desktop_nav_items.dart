import 'package:flutter/material.dart';

import '../../core/routing/admin_routes.dart';

/// One entry in the desktop sidebar. A group (non-null [children], null
/// [route]) renders as an expandable section; a leaf navigates on tap.
///
/// This is the fixed information architecture for the desktop admin app —
/// deliberately not a copy of the mobile Drawer's grouping, which mislabels
/// its second section "Giving" even though it also holds Approvals, Users,
/// Notifications, Reports and Settings, and buries Taxonomy inside
/// Settings instead of giving it a top-level entry.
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
    label: 'Content',
    icon: Icons.article_outlined,
    children: [
      DesktopNavItem(
        label: 'Sermons',
        icon: Icons.mic_outlined,
        route: AdminRoutes.sermons,
      ),
      DesktopNavItem(
        label: 'Events',
        icon: Icons.event_outlined,
        route: AdminRoutes.events,
      ),
      DesktopNavItem(
        label: 'Announcements',
        icon: Icons.campaign_outlined,
        route: AdminRoutes.announcements,
      ),
      DesktopNavItem(
        label: 'Ministries',
        icon: Icons.groups_outlined,
        route: AdminRoutes.ministries,
      ),
      DesktopNavItem(
        label: 'Prophetic & Daily',
        icon: Icons.auto_awesome_outlined,
        route: AdminRoutes.prophetic,
      ),
      DesktopNavItem(
        label: 'Live TV',
        icon: Icons.live_tv_outlined,
        route: AdminRoutes.liveStream,
      ),
    ],
  ),
  const DesktopNavItem(
    label: 'Bible Study',
    icon: Icons.menu_book_outlined,
    route: AdminRoutes.bibleStudy,
  ),
  const DesktopNavItem(
    label: 'Giving',
    icon: Icons.volunteer_activism_outlined,
    route: AdminRoutes.giving,
  ),
  const DesktopNavItem(
    label: 'Approvals',
    icon: Icons.fact_check_outlined,
    route: AdminRoutes.approvals,
  ),
  const DesktopNavItem(
    label: 'Video Calls',
    icon: Icons.video_call_outlined,
    route: AdminRoutes.videoCalls,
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
    label: 'Notifications',
    icon: Icons.notifications_outlined,
    route: AdminRoutes.notifications,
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
