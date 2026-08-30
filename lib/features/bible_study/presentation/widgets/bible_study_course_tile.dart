import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/course_progress.dart';

/// One course in the catalog: a cover swatch, title, thin progress bar
/// + "Day X of Y" readout, and a "Continue" pill — per the 2026-08-17
/// design-token handoff. Mirrors `HabitTile`'s "show the derived
/// progress, not just the catalog entry" shape.
class BibleStudyCourseTile extends StatelessWidget {
  const BibleStudyCourseTile({
    required this.progress,
    required this.onTap,
    super.key,
  });

  final CourseProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int total = progress.totalLessons;
    // Day X of Y counts the lesson in progress, not "lessons finished
    // so far" — a member on day 1 of an 8-day plan has completed 0.
    final int day = (progress.completedLessons + 1).clamp(1, total == 0 ? 1 : total);
    final double fraction = total == 0 ? 0 : progress.completedLessons / total;

    return PremiumCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadii.smRadius,
            child: Container(
              width: 52,
              height: 52,
              color: scheme.secondaryContainer,
              alignment: Alignment.center,
              child: progress.course.imageUrl == null
                  ? Icon(
                      Icons.menu_book_outlined,
                      color: scheme.onSecondaryContainer,
                    )
                  : CachedNetworkImage(
                      imageUrl: progress.course.imageUrl!,
                      fit: BoxFit.cover,
                      width: 52,
                      height: 52,
                      errorWidget: (context, url, error) => Icon(
                        Icons.menu_book_outlined,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  progress.course.title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    SizedBox(
                      width: 60,
                      child: ClipRRect(
                        borderRadius: AppRadii.pillRadius,
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 4,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      total == 0 ? '—' : 'Day $day of $total',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: scheme.outline),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadii.mdRadius,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Continue'),
                SizedBox(width: 2),
                Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
