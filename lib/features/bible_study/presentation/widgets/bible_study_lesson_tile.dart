import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/bible_study_lesson.dart';

/// One lesson within a course: title, scripture reference if set, and
/// a checkmark when the signed-in member has completed it. A null
/// [onTap] renders the lesson visibly locked (dimmed, lock icon) —
/// used for days beyond the member's current progress, per the
/// 2026-08-17 design-token handoff's sequential day-picker gating.
class BibleStudyLessonTile extends StatelessWidget {
  const BibleStudyLessonTile({
    required this.lesson,
    required this.isCompleted,
    required this.onTap,
    super.key,
  });

  final BibleStudyLesson lesson;
  final bool isCompleted;
  final VoidCallback? onTap;

  bool get _isLocked => onTap == null;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Opacity(
      opacity: _isLocked ? 0.5 : 1,
      child: PremiumCard(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson.title, style: textTheme.titleSmall),
                  if (lesson.scriptureReference?.isNotEmpty == true) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      lesson.scriptureReference!,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              _isLocked
                  ? Icons.lock_outline
                  : (isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked),
              color: isCompleted ? scheme.primary : scheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
