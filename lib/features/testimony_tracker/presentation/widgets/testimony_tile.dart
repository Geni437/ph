import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/testimony.dart';

/// A member's own testimony: title/date, a status indicator, and a
/// tap to open the edit form. Mirrors `DreamEntryTile`'s shape.
class TestimonyTile extends StatelessWidget {
  const TestimonyTile({required this.testimony, required this.onTap, super.key});

  final Testimony testimony;
  final VoidCallback onTap;

  String get _statusLabel {
    if (!testimony.isPublic) return 'Private';
    return testimony.isApproved ? 'Public' : 'Pending Review';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color statusColor = !testimony.isPublic
        ? scheme.onSurfaceVariant
        : (testimony.isApproved ? scheme.primary : scheme.tertiary);

    return PremiumCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  testimony.title?.isNotEmpty == true
                      ? testimony.title!
                      : 'Untitled testimony',
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                formatShortDate(testimony.createdAt),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            testimony.description,
            style: textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Chip(
            label: Text(_statusLabel),
            labelStyle: textTheme.labelSmall?.copyWith(color: statusColor),
          ),
        ],
      ),
    );
  }
}
