import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/bible_study_course.dart';
import '../../domain/entities/bible_study_lesson.dart';
import '../providers/bible_study_lessons_provider.dart';
import '../providers/my_completed_lesson_ids_provider.dart';
import '../widgets/bible_study_lesson_tile.dart';
import '../widgets/lesson_day_picker.dart';

/// The lessons within one course — filters the already-fetched
/// `bibleStudyLessonsProvider` list by [course]'s id, no new query.
/// [course] arrives via go_router `extra` from the courses screen,
/// which already has it in memory, the same pattern
/// `DreamEntryFormScreen`/`TestimonyFormScreen` established. A
/// day-picker strip sits above the list, per the 2026-08-17
/// design-token handoff — days beyond the member's progress stay
/// visibly locked until the prior day is completed.
class CourseLessonsScreen extends ConsumerWidget {
  const CourseLessonsScreen({required this.course, super.key});

  final BibleStudyCourse course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLessons = ref.watch(bibleStudyLessonsProvider);
    final Set<String> completedIds =
        ref.watch(myCompletedLessonIdsProvider).value ?? const {};

    return PremiumScaffold(
      title: course.title,
      body: asyncLessons.when(
        data: (allLessons) {
          final List<BibleStudyLesson> lessons =
              allLessons.where((lesson) => lesson.courseId == course.id).toList()
                ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          if (lessons.isEmpty) {
            return const _EmptyState(
              message: 'No lessons in this course yet.',
            );
          }

          void openLesson(BibleStudyLesson lesson) => context.push(
            AppRoutes.bibleStudyLesson(course.id, lesson.id),
            extra: lesson,
          );

          return SafeArea(
            child: MaxWidthCenter(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LessonDayPicker(
                      lessons: lessons,
                      completedIds: completedIds,
                      onSelect: openLesson,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (int index = 0; index < lessons.length; index++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: BibleStudyLessonTile(
                          lesson: lessons[index],
                          isCompleted: completedIds.contains(lessons[index].id),
                          onTap:
                              index == 0 ||
                                  completedIds.contains(lessons[index - 1].id)
                              ? () => openLesson(lessons[index])
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load lessons.",
          onRetry: () => ref.invalidate(bibleStudyLessonsProvider),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
