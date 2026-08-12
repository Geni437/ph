import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/bible_study_course.dart';
import '../../domain/entities/bible_study_lesson.dart';
import '../providers/bible_study_lessons_provider.dart';
import '../providers/my_completed_lesson_ids_provider.dart';
import '../widgets/bible_study_lesson_tile.dart';

/// The lessons within one course — filters the already-fetched
/// `bibleStudyLessonsProvider` list by [course]'s id, no new query.
/// [course] arrives via go_router `extra` from the courses screen,
/// which already has it in memory, the same pattern
/// `DreamEntryFormScreen`/`TestimonyFormScreen` established.
class CourseLessonsScreen extends ConsumerWidget {
  const CourseLessonsScreen({required this.course, super.key});

  final BibleStudyCourse course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLessons = ref.watch(bibleStudyLessonsProvider);
    final Set<String> completedIds =
        ref.watch(myCompletedLessonIdsProvider).value ?? const {};

    return Scaffold(
      appBar: PremiumAppBar(title: course.title),
      body: asyncLessons.when(
        data: (allLessons) {
          final List<BibleStudyLesson> lessons = allLessons
              .where((lesson) => lesson.courseId == course.id)
              .toList();
          if (lessons.isEmpty) {
            return const _EmptyState(
              message: 'No lessons in this course yet.',
            );
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: lessons.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final BibleStudyLesson lesson = lessons[index];
                return BibleStudyLessonTile(
                  lesson: lesson,
                  isCompleted: completedIds.contains(lesson.id),
                  onTap: () => context.push(
                    AppRoutes.bibleStudyLesson(course.id, lesson.id),
                    extra: lesson,
                  ),
                );
              },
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
