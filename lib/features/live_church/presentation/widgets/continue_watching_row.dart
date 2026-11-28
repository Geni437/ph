import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/sermon_progress.dart';
import '../providers/playback_history_provider.dart';

/// A derived view over `playbackHistoryProvider` (see
/// `continueWatchingProvider`) — not a separate fetch. Matches the
/// reference prototype's single horizontal row exactly (108×70 thumbnail,
/// title, meta, 4px progress bar) — stacked if more than one item is in
/// progress. Shows a placeholder sample tile instead of disappearing when
/// nobody has started watching anything yet, so Home always has a
/// Continue Watching section to show.
class ContinueWatchingRow extends ConsumerWidget {
  const ContinueWatchingRow({required this.onTapSermon, super.key});

  final ValueChanged<String> onTapSermon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<SermonProgress> items =
        ref.watch(continueWatchingProvider).value ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Continue watching', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          _PlaceholderContinueWatchingTile(
            onTap: () => context.go(AppRoutes.sermons),
          )
        else
          for (int i = 0; i < items.length; i++) ...[
            if (i != 0) const SizedBox(height: AppSpacing.sm),
            _ContinueWatchingTile(
              progress: items[i],
              onTap: () => onTapSermon(items[i].sermon.id),
            ),
          ],
      ],
    );
  }
}

/// Shown in place of a real in-progress sermon when nobody's started
/// watching anything yet — same layout as [_ContinueWatchingTile], sample
/// copy instead of real data, taps through to Messages to actually start
/// one.
class _PlaceholderContinueWatchingTile extends StatelessWidget {
  const _PlaceholderContinueWatchingTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardSmRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: AppRadii.cardSmRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            const ClipRRect(
              borderRadius: AppRadii.thumbRadius,
              child: SizedBox(
                width: 108,
                height: 70,
                child: _ThumbFallback(),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Start a message',
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Pick up where you left off, once you start watching',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: AppRadii.smRadius,
                    child: LinearProgressIndicator(
                      value: 0,
                      minHeight: 4,
                      backgroundColor: scheme.outlineVariant,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueWatchingTile extends StatelessWidget {
  const _ContinueWatchingTile({required this.progress, required this.onTap});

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

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.cardSmRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: AppRadii.cardSmRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppRadii.thumbRadius,
              child: SizedBox(
                width: 108,
                height: 70,
                child: thumbnailUrl != null
                    ? CachedNetworkImage(
                        imageUrl: thumbnailUrl,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) =>
                            const _ThumbFallback(),
                      )
                    : const _ThumbFallback(),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    progress.sermon.title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    progress.sermon.speaker ?? 'Awaken City Church',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: AppRadii.smRadius,
                    child: LinearProgressIndicator(
                      value: fraction,
                      minHeight: 4,
                      backgroundColor: scheme.outlineVariant,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThumbFallback extends StatelessWidget {
  const _ThumbFallback();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Text(
        'Awaken',
        style: GoogleFonts.fraunces(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: scheme.tertiary,
        ),
      ),
    );
  }
}
