import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/habit_progress.dart';
import '../providers/check_in_view_model.dart';

/// One habit: name/description, a streak badge, and a checkbox toggle
/// for "did you do this today" — a `CheckboxListTile` so the streak
/// text and checkbox are read together by a screen reader, the same
/// reasoning `SwitchListTile` was chosen over a bare `Switch` in
/// Phase 7's `PrayerRequestForm`.
class HabitTile extends ConsumerWidget {
  const HabitTile({required this.progress, super.key});

  final HabitProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String habitId = progress.habit.id;
    final bool isSaving = ref.watch(
      checkInViewModelProvider(habitId).select((state) => state.isLoading),
    );

    final String streakLabel = progress.currentStreak > 0
        ? '${progress.currentStreak}-day streak'
        : 'Start your streak today';

    return PremiumCard(
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: progress.isCheckedToday,
        onChanged: isSaving
            ? null
            : (value) => ref
                .read(checkInViewModelProvider(habitId).notifier)
                .setCheckedIn(checked: value ?? false),
        title: Text(progress.habit.name, style: textTheme.titleSmall),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (progress.habit.description != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                progress.habit.description!,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            Text(
              streakLabel,
              style: textTheme.labelMedium?.copyWith(color: scheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}
