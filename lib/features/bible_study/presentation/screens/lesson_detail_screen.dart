import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/bible_study_lesson.dart';
import '../providers/lesson_completion_view_model.dart';
import '../providers/my_completed_lesson_ids_provider.dart';

/// A lesson's full content — scripture reference, body text, and a
/// completion toggle. [lesson] arrives via go_router `extra` from the
/// course-lessons screen, which already has it in memory.
class LessonDetailScreen extends ConsumerWidget {
  const LessonDetailScreen({required this.lesson, super.key});

  final BibleStudyLesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isCompleted =
        ref.watch(myCompletedLessonIdsProvider).value?.contains(lesson.id) ??
        false;
    final bool isSaving = ref.watch(
      lessonCompletionViewModelProvider(
        lesson.id,
      ).select((state) => state.isLoading),
    );

    return Scaffold(
      appBar: PremiumAppBar(title: lesson.title),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lesson.scriptureReference?.isNotEmpty == true) ...[
                  Text(
                    lesson.scriptureReference!,
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text(lesson.body, style: textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xxl),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: isCompleted,
                  onChanged: isSaving
                      ? null
                      : (value) => ref
                          .read(
                            lessonCompletionViewModelProvider(
                              lesson.id,
                            ).notifier,
                          )
                          .setCompleted(completed: value ?? false),
                  title: const Text('Mark as complete'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
