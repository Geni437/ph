import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../screens/lesson_step_args.dart';

/// The mini plan card + "N of 2" badge shown atop both the Devotional
/// and Scripture step screens, per the 2026-08-17 design-token
/// handoff.
class LessonStepHeader extends StatelessWidget {
  const LessonStepHeader({required this.args, required this.step, super.key});

  final LessonStepArgs args;

  /// 1 for Devotional, 2 for Scripture.
  final int step;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: AppRadii.smRadius,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.menu_book_outlined,
              size: 18,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(args.course.title, style: textTheme.titleSmall),
                Text(
                  'Day ${args.dayNumber} of ${args.totalDays}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: AppRadii.pillRadius,
            ),
            child: Text('$step of 2', style: textTheme.labelSmall),
          ),
        ],
      ),
    );
  }
}
