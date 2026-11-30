import 'package:flutter/material.dart';

import '../../core/theming/app_colors.dart';

/// What a status means, not what colour it is. Pages pick a tone; the chip
/// resolves it against the theme so dark mode follows.
enum ChipTone { good, warn, bad, neutral, accent, live }

Color chipToneColor(BuildContext context, ChipTone tone) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  return switch (tone) {
    ChipTone.good => dark ? AppColors.statusUpDark : AppColors.statusUpLight,
    ChipTone.warn => dark ? AppColors.statusWaitDark : AppColors.statusWaitLight,
    ChipTone.bad => scheme.error,
    ChipTone.live => dark ? AppColors.onAirDark : AppColors.onAirLight,
    ChipTone.accent => scheme.primary,
    ChipTone.neutral => scheme.onSurfaceVariant,
  };
}

/// A small tinted pill: status, type or role. Text always carries the
/// meaning; the colour only reinforces it.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {this.tone = ChipTone.neutral, this.icon, super.key});

  final String label;
  final ChipTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color color = chipToneColor(context, tone);
    return Container(
      padding: EdgeInsets.fromLTRB(icon == null ? 8 : 6, 3, 8, 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: tone == ChipTone.neutral ? 0.08 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Bold title with a muted second line, for the first column of a table.
class TitleCell extends StatelessWidget {
  const TitleCell(this.title, {this.subtitle, this.maxWidth = 360, super.key});

  final String title;
  final String? subtitle;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (subtitle != null && subtitle!.isNotEmpty)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

/// Tabular figures, right where amounts and counts sit in a table.
class NumberCell extends StatelessWidget {
  const NumberCell(this.value, {this.muted = false, super.key});

  final String value;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: muted ? Theme.of(context).colorScheme.onSurfaceVariant : null,
      ),
    );
  }
}

/// The row-level delete action: a quiet grey bin that turns red only when
/// pointed at, so it never outshouts the row's content. Every table uses
/// this rather than a permanently red icon.
class RowDeleteButton extends StatelessWidget {
  const RowDeleteButton({required this.onPressed, this.tooltip = 'Delete', super.key});

  final VoidCallback? onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(Icons.delete_outline, size: 20),
      onPressed: onPressed,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)
              ? scheme.error
              : scheme.onSurfaceVariant,
        ),
        overlayColor: WidgetStatePropertyAll(scheme.error.withValues(alpha: 0.08)),
      ),
    );
  }
}
