import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/dream_entry.dart';

/// A member's own entry — title/date, mood and tag chips if set, and a
/// share indicator. Tapping opens the same form pre-filled for editing.
class DreamEntryTile extends StatelessWidget {
  const DreamEntryTile({required this.entry, required this.onTap, super.key});

  final DreamEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.title?.isNotEmpty == true ? entry.title! : 'Untitled dream',
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (entry.isShared)
                Icon(Icons.forum_outlined, size: 18, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                formatShortDate(entry.dreamDate),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            entry.description,
            style: textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (entry.mood != null || entry.tagName != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (entry.mood != null) Chip(label: Text(entry.mood!.label)),
                if (entry.tagName != null) Chip(label: Text(entry.tagName!)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
