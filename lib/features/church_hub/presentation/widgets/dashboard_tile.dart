import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';

/// Shared tile shape for `QuickActionsRow` and `NavigationCardsGrid` —
/// both are icon+label shortcuts into sections, some of which don't exist
/// yet. A tile with no [onTap] renders visibly inert (dimmed, no ripple, a
/// "Soon" chip) rather than pretending a destination exists.
class DashboardTile extends StatelessWidget {
  const DashboardTile({
    required this.icon,
    required this.label,
    this.onTap,
    this.compact = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool compact;

  bool get _enabled => onTap != null;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double opacity = _enabled ? 1 : 0.5;

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: compact ? 16 : 28, color: scheme.primary),
        SizedBox(height: compact ? AppSpacing.xs : AppSpacing.sm),
        Text(
          label,
          style: (compact ? textTheme.labelSmall : textTheme.labelMedium)
              ?.copyWith(color: scheme.onSurface),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (!_enabled) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Soon',
            style: textTheme.labelSmall?.copyWith(color: scheme.tertiary),
          ),
        ],
      ],
    );

    return Opacity(
      opacity: opacity,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.mdRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.mdRadius,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.xs : AppSpacing.sm,
              vertical: compact ? AppSpacing.xs : AppSpacing.md,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
