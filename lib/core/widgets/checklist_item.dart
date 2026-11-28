import 'package:flutter/material.dart';

import '../theming/app_spacing.dart';

/// A plan-day checklist row — per design-handoff/DESIGN_SPEC.md §4: a
/// 44px round check (on: primary fill with a dark check; off: a 2px
/// outline ring), an overline "kind", a title (struck through and
/// secondary-colored when done), optional meta text, and a chevron.
class ChecklistItem extends StatelessWidget {
  const ChecklistItem({
    required this.kind,
    required this.title,
    required this.done,
    this.meta,
    this.onTap,
    super.key,
  });

  final String kind;
  final String title;
  final bool done;
  final String? meta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? scheme.primary : null,
                border: done
                    ? null
                    : Border.all(color: scheme.surfaceContainerHighest, width: 2),
              ),
              child: done
                  ? Icon(Icons.check, color: scheme.onPrimary, size: 20)
                  : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    kind.toUpperCase(),
                    style: textTheme.labelMedium?.copyWith(
                      color: done ? scheme.onSurfaceVariant : scheme.primary,
                    ),
                  ),
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      color: done ? scheme.onSurfaceVariant : null,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (meta != null)
                    Text(
                      meta!,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
