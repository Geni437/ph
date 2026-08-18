import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/bible_study_lesson.dart';

/// A horizontally-scrolling day-picker strip — one circle per lesson,
/// showing done/current/locked state — per the 2026-08-17 design-token
/// handoff. Days beyond the member's progress are visibly locked; tapping
/// an unlocked day jumps straight to it rather than scrolling the list.
class LessonDayPicker extends StatelessWidget {
  const LessonDayPicker({
    required this.lessons,
    required this.completedIds,
    required this.onSelect,
    super.key,
  });

  final List<BibleStudyLesson> lessons;
  final Set<String> completedIds;
  final ValueChanged<BibleStudyLesson> onSelect;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: SizedBox(
        height: 64,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: lessons.length,
          separatorBuilder: (context, index) =>
              const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, index) {
            final BibleStudyLesson lesson = lessons[index];
            final bool isDone = completedIds.contains(lesson.id);
            final bool isUnlocked =
                index == 0 || completedIds.contains(lessons[index - 1].id);

            return _DayCircle(
              day: index + 1,
              isDone: isDone,
              isUnlocked: isUnlocked,
              onTap: isUnlocked ? () => onSelect(lesson) : null,
            );
          },
        ),
      ),
    );
  }
}

class _DayCircle extends StatelessWidget {
  const _DayCircle({
    required this.day,
    required this.isDone,
    required this.isUnlocked,
    required this.onTap,
  });

  final int day;
  final bool isDone;
  final bool isUnlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color background = isDone ? scheme.primary : scheme.surfaceContainerHighest;
    final Color foreground = isDone ? scheme.onPrimary : scheme.onSurface;

    return Opacity(
      opacity: isUnlocked ? 1 : 0.4,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(shape: BoxShape.circle, color: background),
              alignment: Alignment.center,
              child: isDone
                  ? Icon(Icons.check, size: 16, color: foreground)
                  : Text(
                      '$day',
                      style: textTheme.labelMedium?.copyWith(color: foreground),
                    ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Day $day',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
