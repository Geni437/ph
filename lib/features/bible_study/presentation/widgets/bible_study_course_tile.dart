import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/course_progress.dart';

/// One course in the catalog: title, description, and a "X of Y
/// lessons complete" progress readout with a bar — mirrors
/// `HabitTile`'s "show the derived progress, not just the catalog
/// entry" shape, minus the checkbox since completion happens per
/// lesson, not per course.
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
    final int completed = progress.completedLessons;
    final double fraction = total == 0 ? 0 : completed / total;

    return PremiumCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(progress.course.title, style: textTheme.titleSmall),
          if (progress.course.description?.isNotEmpty == true) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              progress.course.description!,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: fraction),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$completed of $total lessons complete',
            style: textTheme.labelMedium?.copyWith(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}
