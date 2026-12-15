import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/testimony.dart';

const String loveTooltip = 'Love this';
const String encouragedTooltip = 'This encouraged me';

/// The two reactions under a testimony: heart and thumbs-up, each with its
/// count; the member's own reaction is filled with colour.
class ReactionBar extends StatelessWidget {
  const ReactionBar({required this.testimony, required this.onReact, super.key});

  final Testimony testimony;
  final ValueChanged<ReactionKind> onReact;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ReactionPill(
        icon: LucideIcons.heart,
        tooltip: loveTooltip,
        count: testimony.hearts,
        selected: testimony.myReaction == ReactionKind.heart,
        onTap: () => onReact(ReactionKind.heart),
      ),
      const SizedBox(width: AppSpacing.sm),
      ReactionPill(
        icon: LucideIcons.thumbsUp,
        tooltip: encouragedTooltip,
        count: testimony.thumbs,
        selected: testimony.myReaction == ReactionKind.thumbsUp,
        onTap: () => onReact(ReactionKind.thumbsUp),
      ),
    ],
  );
}

class ReactionPill extends StatelessWidget {
  const ReactionPill({
    required this.icon,
    required this.tooltip,
    required this.count,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color tint = icon == LucideIcons.heart ? const Color(0xFFC0392B) : scheme.primary;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: '$tooltip, $count${selected ? ', selected' : ''}',
        excludeSemantics: true,
        child: Material(
          color: selected ? tint.withValues(alpha: 0.12) : scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.pillRadius,
            side: BorderSide(color: selected ? tint : scheme.outlineVariant, width: selected ? 1.5 : 1),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 80),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 20, color: selected ? tint : scheme.onSurfaceVariant),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '$count',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: selected ? tint : scheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Read-only counts on cards (the feed and Home).
class ReactionCounts extends StatelessWidget {
  const ReactionCounts({required this.testimony, this.color, super.key});

  final Testimony testimony;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final TextStyle? style = Theme.of(context).textTheme.bodyMedium?.copyWith(color: c);
    Widget one(IconData icon, int n, bool mine) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: mine ? (icon == LucideIcons.heart ? const Color(0xFFC0392B) : null) : c),
        const SizedBox(width: 4),
        Text('$n', style: style),
      ],
    );
    return Semantics(
      label: '${testimony.hearts} loved, ${testimony.thumbs} encouraged',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          one(LucideIcons.heart, testimony.hearts, testimony.myReaction == ReactionKind.heart),
          const SizedBox(width: AppSpacing.md),
          one(LucideIcons.thumbsUp, testimony.thumbs, testimony.myReaction == ReactionKind.thumbsUp),
        ],
      ),
    );
  }
}
