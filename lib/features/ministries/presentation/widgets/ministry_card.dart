import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/ministry.dart';

/// The base ministry-list tile — reused by `MinistriesScreen`'s browse
/// list and `MyMinistriesScreen`'s "approved" list.
class MinistryCard extends StatelessWidget {
  const MinistryCard({required this.ministry, required this.onTap, super.key});

  final Ministry ministry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadii.mdRadius,
            child: ministry.imageUrl != null
                ? Image.network(
                    ministry.imageUrl!,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _MinistryThumbnailPlaceholder(scheme: scheme),
                  )
                : _MinistryThumbnailPlaceholder(scheme: scheme),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ministry.name,
                  style: textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (ministry.meetingSchedule != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ministry.meetingSchedule!,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (ministry.location != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ministry.location!,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (ministry.categoryName != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ministry.categoryName!,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MinistryThumbnailPlaceholder extends StatelessWidget {
  const _MinistryThumbnailPlaceholder({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.groups_outlined, color: scheme.onSurfaceVariant),
    );
  }
}
