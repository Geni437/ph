import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/theming/app_colors.dart';
import '../../core/theming/app_spacing.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/profile/presentation/providers/current_profile_provider.dart';
import 'desktop_nav_items.dart';

const double _sidebarWidth = 248;

/// The desktop admin app's persistent frame: a deep-olive sidebar for the
/// grouped [desktopNavItems], a slim header with the section title, and a
/// [body] outlet for the active module. Every desktop module renders inside
/// this; none re-implements its own top-level scaffold.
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
          Expanded(
            child: Column(
              children: [
                _Header(title: active?.label ?? AppConfig.adminAppName),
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

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  static const List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime now = DateTime.now();
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Text(title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const Spacer(),
          Text(
            '${_days[now.weekday - 1]} ${now.day} ${_months[now.month - 1]}',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.activeRoute});

  final String activeRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      width: _sidebarWidth,
      color: dark ? AppColors.railOliveDark : AppColors.railOlive,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: AppColors.lightBg, borderRadius: BorderRadius.circular(10)),
                  child: Image.asset('assets/branding/awaken_logo_icon.png', fit: BoxFit.contain),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Awaken City Church',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(color: AppColors.railInk, fontWeight: FontWeight.w700),
                      ),
                      Text('Admin', style: text.bodySmall?.copyWith(color: AppColors.railInkMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
              children: [
                for (final item in desktopNavItems) ...[
                  if (item.section != null) _SectionLabel(item.section!, first: item == desktopNavItems.first),
                  _NavEntry(item: item, activeRoute: activeRoute),
                ],
              ],
            ),
          ),
          const _AccountFooter(),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label, {required this.first});

  final String label;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, first ? AppSpacing.xs : AppSpacing.lg, AppSpacing.md, AppSpacing.xs),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.railInkMuted,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NavEntry extends StatefulWidget {
  const _NavEntry({required this.item, required this.activeRoute});

  final DesktopNavItem item;
  final String activeRoute;

  @override
  State<_NavEntry> createState() => _NavEntryState();
}

class _NavEntryState extends State<_NavEntry> {
  bool _hover = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final DesktopNavItem item = widget.item;
    if (item.isGroup) {
      return Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(item.icon, color: AppColors.railInkMuted),
          title: Text(item.label, style: const TextStyle(color: AppColors.railInk)),
          iconColor: AppColors.railInk,
          collapsedIconColor: AppColors.railInkMuted,
          initiallyExpanded: item.children.any((c) => c.route == widget.activeRoute),
          childrenPadding: const EdgeInsets.only(left: AppSpacing.lg),
          children: [for (final child in item.children) _NavEntry(item: child, activeRoute: widget.activeRoute)],
        ),
      );
    }

    final bool selected = item.route == widget.activeRoute;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Semantics(
        selected: selected,
        button: true,
        // Focusable so the rail works from the keyboard: Tab reaches each
        // item, Enter or Space opens it, and focus shows a lime outline.
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (value) => setState(() => _hover = value),
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => context.go(item.route!)),
          },
          child: GestureDetector(
            onTap: () => context.go(item.route!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.railActive
                    : (_hover || _focused ? AppColors.railHover : Colors.transparent),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _focused ? AppColors.railAccent : Colors.transparent, width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(item.icon, size: 20, color: selected ? AppColors.railAccent : AppColors.railInkMuted),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: selected ? AppColors.railInk : AppColors.railInkMuted,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountFooter extends ConsumerWidget {
  const _AccountFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final String name = ref.watch(currentProfileProvider).whenOrNull(data: (p) => p.displayName) ?? '';
    final String initial = name.trim().isEmpty ? 'A' : name.trim()[0].toUpperCase();
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.md),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.railActive)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.railAccent,
            child: Text(
              initial,
              style: text.labelLarge?.copyWith(color: AppColors.railOlive, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.isEmpty ? 'Signed in' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: AppColors.railInk, fontWeight: FontWeight.w600),
                ),
                Text('Administrator', style: text.bodySmall?.copyWith(color: AppColors.railInkMuted)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout, size: 20, color: AppColors.railInkMuted),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}
