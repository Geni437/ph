import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/sermon_progress.dart';
import '../providers/playback_history_provider.dart';

/// A derived view over `playbackHistoryProvider` (see
/// `continueWatchingProvider`) — not a separate fetch. Renders nothing when
/// there's nothing in progress.
class ContinueWatchingRow extends ConsumerWidget {
  const ContinueWatchingRow({required this.onTapSermon, super.key});

  final ValueChanged<String> onTapSermon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<SermonProgress> items =
        ref.watch(continueWatchingProvider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();

    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Continue Watching', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final SermonProgress progress = items[index];
              return _ContinueWatchingCard(
                progress: progress,
                onTap: () => onTapSermon(progress.sermon.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ContinueWatchingCard extends StatelessWidget {
  const _ContinueWatchingCard({required this.progress, required this.onTap});

  final SermonProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int? durationSeconds = progress.durationSeconds;
    final double fraction = (durationSeconds != null && durationSeconds > 0)
        ? (progress.positionSeconds / durationSeconds).clamp(0.0, 1.0)
        : 0.0;
    final String? thumbnailUrl = progress.sermon.thumbnailUrl;

    return SizedBox(
      width: 180,
      child: PremiumCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: AppRadii.smRadius,
              child: thumbnailUrl != null
                  ? CachedNetworkImage(
                      imageUrl: thumbnailUrl,
                      width: double.infinity,
                      height: 72,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 72,
                        color: scheme.surfaceContainerHighest,
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 72,
                        color: scheme.surfaceContainerHighest,
                      ),
                    )
                  : Container(
                      height: 72,
                      color: scheme.surfaceContainerHighest,
                    ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              progress.sermon.title,
              style: textTheme.labelMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: AppRadii.smRadius,
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 4,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
