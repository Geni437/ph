import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/ministry.dart';

/// The base ministry-list tile — reused by `MinistriesScreen`'s browse
/// list and `MyMinistriesScreen`'s "approved" list.
class MinistryCard extends StatelessWidget {
  const MinistryCard({
    required this.ministry,
    required this.onTap,
    this.heroTag,
    super.key,
  });

  final Ministry ministry;
  final VoidCallback onTap;

  /// When set, wraps the thumbnail in a [Hero] so it flies into a
  /// matching tag on the pushed detail screen. Left unset on lists
  /// where the same ministry could appear twice on screen at once,
  /// which would otherwise collide.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget thumbnail = ClipRRect(
      borderRadius: AppRadii.mdRadius,
      child: ministry.imageUrl != null
          ? CachedNetworkImage(
              imageUrl: ministry.imageUrl!,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  _MinistryThumbnailPlaceholder(scheme: scheme),
              errorWidget: (context, url, error) =>
                  _MinistryThumbnailPlaceholder(scheme: scheme),
            )
          : _MinistryThumbnailPlaceholder(scheme: scheme),
    );

    return PremiumCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heroTag == null)
            thumbnail
          else
            Hero(tag: heroTag!, child: thumbnail),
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
