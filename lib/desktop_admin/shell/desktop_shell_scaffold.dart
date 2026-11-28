import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/theming/app_spacing.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import 'desktop_nav_items.dart';

const double _sidebarWidth = 260;

/// The desktop admin app's persistent frame: a sidebar for the fixed
/// [desktopNavItems] information architecture, a top bar showing the
/// current section's title plus sign-out, and a [body] outlet for
/// whichever module route is active. Every desktop module screen is
/// rendered inside this — it never re-implements its own top-level
/// scaffold the way each mobile admin screen does.
class DesktopShellScaffold extends ConsumerWidget {
  const DesktopShellScaffold({required this.body, super.key});

  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String location = GoRouterState.of(context).matchedLocation;
    final DesktopNavItem? active = _findActive(desktopNavItems, location);

    return Scaffold(
      body: Row(
        children: [
          _Sidebar(activeRoute: active?.route ?? location),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                _TopBar(title: active?.label ?? AppConfig.adminAppName),
                const Divider(height: 1),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DesktopNavItem? _findActive(List<DesktopNavItem> items, String location) {
    for (final item in items) {
      if (item.route == location) return item;
      final DesktopNavItem? childMatch = _findActive(item.children, location);
      if (childMatch != null) return childMatch;
    }
    return null;
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      child: Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const Spacer(),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.activeRoute});

  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _sidebarWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              AppConfig.adminAppName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              children: [
                for (final item in desktopNavItems)
                  _NavEntry(item: item, activeRoute: activeRoute),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavEntry extends StatelessWidget {
  const _NavEntry({required this.item, required this.activeRoute});

  final DesktopNavItem item;
  final String activeRoute;

  bool get _containsActive =>
      item.route == activeRoute ||
      item.children.any((c) => c.route == activeRoute);

  @override
  Widget build(BuildContext context) {
    if (item.isGroup) {
      return ExpansionTile(
        leading: Icon(item.icon),
        title: Text(item.label),
        initiallyExpanded: _containsActive,
        childrenPadding: const EdgeInsets.only(left: AppSpacing.lg),
        children: [
          for (final child in item.children)
            _NavEntry(item: child, activeRoute: activeRoute),
        ],
      );
    }

    final bool selected = item.route == activeRoute;
    return ListTile(
      leading: Icon(item.icon),
      title: Text(item.label),
      selected: selected,
      selectedTileColor: Theme.of(
        context,
      ).colorScheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      onTap: () => context.go(item.route!),
    );
  }
}
