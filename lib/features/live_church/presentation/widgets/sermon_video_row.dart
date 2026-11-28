import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/sermon.dart';
import '../utils/sermon_formatting.dart';
import 'download_button.dart';

/// One row in the Messages "Latest" list — per design-handoff/
/// DESIGN_SPEC.md §4 VideoRow: 100×66 thumbnail (tag text + small gold
/// play dot), title, meta, and a save/download button (the existing
/// [DownloadButton] — same offline-download feature, not a separate
/// "save" concept).
class SermonVideoRow extends StatelessWidget {
  const SermonVideoRow({
    required this.sermon,
    required this.onTap,
    super.key,
  });

  final Sermon sermon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onTap,
            child: Row(
              children: [
                _Thumbnail(sermon: sermon),
                const SizedBox(width: AppSpacing.md),
              ],
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sermon.title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      formatSermonDate(sermon.publishedAt),
                      'Facebook',
                    ].join(' · '),
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          DownloadButton(sermon: sermon),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.sermon});

  final Sermon sermon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String tag = (sermon.categoryName ?? 'MESSAGE').toUpperCase();

    return ClipRRect(
      borderRadius: AppRadii.thumbRadius,
      child: SizedBox(
        width: 100,
        height: 66,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
                ),
                child: sermon.thumbnailUrl != null
                    ? CachedNetworkImage(
                        imageUrl: sermon.thumbnailUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => _TagLabel(tag: tag),
                      )
                    : _TagLabel(tag: tag),
              ),
            ),
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.play,
                  size: 10,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagLabel extends StatelessWidget {
  const _TagLabel({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          tag,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: scheme.tertiary,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
