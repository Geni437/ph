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
  const SermonCard({required this.sermon, required this.onTap, super.key});

  final Sermon sermon;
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
            child: sermon.thumbnailUrl != null
                ? Image.network(
                    sermon.thumbnailUrl!,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _ThumbnailPlaceholder(scheme: scheme, sermon: sermon),
                  )
                : _ThumbnailPlaceholder(scheme: scheme, sermon: sermon),
          ),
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
