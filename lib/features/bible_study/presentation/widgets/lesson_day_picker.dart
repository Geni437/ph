import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/bible_study_lesson.dart';

/// A horizontally-scrolling day-picker strip, per the 2026-08-17
/// design-token handoff: a checkmark for finished days, a filled
/// circle for the current day, a plain dimmed number for days still
/// locked. Tapping a finished or current day jumps straight to it;
/// locked days beyond the member's progress can't be tapped.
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
    // The first not-yet-completed lesson is "current" — everything
    // after it stays locked until it's done.
    final int currentIndex = lessons.indexWhere(
      (lesson) => !completedIds.contains(lesson.id),
    );
    final int effectiveCurrentIndex = currentIndex == -1
        ? lessons.length - 1
        : currentIndex;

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
            final bool isCurrent = index == effectiveCurrentIndex;
            final bool isUnlocked = isDone || isCurrent;

            return _DayCircle(
              day: index + 1,
              isDone: isDone,
              isCurrent: isCurrent,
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
    required this.isCurrent,
    required this.isUnlocked,
    required this.onTap,
  });

  final int day;
  final bool isDone;
  final bool isCurrent;
  final bool isUnlocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Widget content = isDone
        ? Icon(Icons.check, size: 18, color: scheme.primary)
        : Text(
            '$day',
            style: textTheme.labelMedium?.copyWith(
              color: isCurrent ? scheme.onPrimary : scheme.onSurfaceVariant,
              fontWeight: isCurrent ? FontWeight.w600 : null,
            ),
          );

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
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? scheme.primary : null,
              ),
              alignment: Alignment.center,
              child: content,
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
