import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/sermon.dart';
import '../utils/sermon_formatting.dart';

/// The base sermon-list tile — reused by `SermonsScreen`'s browse list, the
/// Podcasts tab (the same sermons, filtered to audio-first), and
/// `MySermonsScreen`'s History/Bookmarks tabs.
class SermonCard extends StatelessWidget {
  const SermonCard({
    required this.sermon,
    required this.onTap,
    this.heroTag,
    super.key,
  });

  final Sermon sermon;
  final VoidCallback onTap;

  /// When set, wraps the thumbnail in a [Hero] so it flies into a
  /// matching tag on the pushed detail screen. Left unset on lists
  /// where the same sermon could appear twice on screen at once (e.g.
  /// simultaneously in a "Bookmarks" and "History" tab), which would
  /// otherwise collide.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget thumbnail = ClipRRect(
      borderRadius: AppRadii.mdRadius,
      child: sermon.thumbnailUrl != null
          ? CachedNetworkImage(
              imageUrl: sermon.thumbnailUrl!,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  _ThumbnailPlaceholder(scheme: scheme, sermon: sermon),
              errorWidget: (context, url, error) =>
                  _ThumbnailPlaceholder(scheme: scheme, sermon: sermon),
            )
          : _ThumbnailPlaceholder(scheme: scheme, sermon: sermon),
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
                  sermon.title,
                  style: textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (sermon.speaker != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    sermon.speaker!,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      sermon.hasVideo
                          ? Icons.play_circle_outline
                          : Icons.headphones_outlined,
                      size: 14,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        [
                          formatSermonDate(sermon.publishedAt),
                          if (sermon.durationSeconds != null)
                            formatClockDuration(
                              Duration(seconds: sermon.durationSeconds!),
                            ),
                        ].join(' · '),
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThumbnailPlaceholder extends StatelessWidget {
  const _ThumbnailPlaceholder({required this.scheme, required this.sermon});

  final ColorScheme scheme;
  final Sermon sermon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        sermon.hasVideo ? Icons.play_circle_outline : Icons.headphones_outlined,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
