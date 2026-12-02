import 'package:flutter/material.dart';

import 'brand_art.dart';

/// One destination in a [PremiumBottomNavBar].
class PremiumNavItem {
  const PremiumNavItem({required this.icon, required this.activeIcon, required this.label, this.brand});

  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// The ministry's illustrated icon for this tab: a flat silhouette when
  /// idle, the gold glyph when selected. [icon] is used when null.
  final BrandIcon? brand;
}

/// The app's bottom tab bar: Material 3's navigation bar (pill indicator on
/// the active tab, 48dp+ targets, system Back and accessibility built in),
/// themed with the brand's olive. Five destinations: Home, Messages, Bible,
/// Plans, Give.
class PremiumBottomNavBar extends StatelessWidget {
  const PremiumBottomNavBar({required this.items, required this.currentIndex, required this.onTap, super.key});

  final List<PremiumNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: NavigationBar(
        height: 68,
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall?.copyWith(
            fontSize: 12,
            letterSpacing: 0.1,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: item.brand == null
                  ? Icon(item.icon, size: 22, color: scheme.onSurfaceVariant)
                  : BrandGlyph(item.brand!, size: 26, color: scheme.onSurfaceVariant),
              selectedIcon: item.brand == null
                  ? Icon(item.activeIcon, size: 22, color: scheme.onPrimaryContainer)
                  : BrandGlyph(item.brand!, size: 26),
              label: item.label,
            ),
        ],
      ),
    );
  }
}
