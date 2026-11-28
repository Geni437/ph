import 'package:flutter/material.dart';

import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

/// A selectable card (fund, payment method, plan) — per design-handoff/
/// DESIGN_SPEC.md §4: off state is `surface` + `border`; on state is a
/// `primaryContainer`-tinted background with a primary-colored border.
class OptionCard extends StatelessWidget {
  const OptionCard({
    required this.child,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Widget child;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardSmRadius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
          borderRadius: AppRadii.cardSmRadius,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: child,
      ),
    );
  }
}
