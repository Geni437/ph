import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../bible_study/domain/entities/bible_study_course.dart';
import '../../../bible_study/domain/entities/bible_study_lesson.dart';
import '../providers/admin_bible_study_provider.dart';
import '../providers/bible_study_lesson_delete_view_model.dart';

/// Lessons for one course — [course] arrives via `extra` from the courses
/// list screen. Filters the shared "every lesson across every course"
/// provider client-side, the same shape the member-facing
/// `course_lessons_screen.dart` already established.
class BibleStudyLessonsAdminScreen extends ConsumerWidget {
  const BibleStudyLessonsAdminScreen({required this.course, super.key});

  final BibleStudyCourse course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLessons = ref.watch(adminBibleStudyLessonsProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: course.title,
        actions: [
          IconButton(
            tooltip: 'Add Day',
            icon: const Icon(Icons.add),
            onPressed: () =>
                context.push(AdminRoutes.bibleStudyLessonNew(course.id)),
          ),
        ],
      ),
      body: asyncLessons.when(
        data: (allLessons) {
          final lessons = allLessons
              .where((lesson) => lesson.courseId == course.id)
              .toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          if (lessons.isEmpty) {
            return const _EmptyState(
              message: 'No days yet. Add Day 1 to get started.',
            );
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: lessons.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => _LessonTile(
                courseId: course.id,
                lesson: lessons[index],
                dayNumber: index + 1,
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load lessons.",
          onRetry: () => ref.invalidate(adminBibleStudyLessonsProvider),
        ),
      ),
    );
  }
}

class _LessonTile extends ConsumerWidget {
  const _LessonTile({
    required this.courseId,
    required this.lesson,
    required this.dayNumber,
  });

  final String courseId;
  final BibleStudyLesson lesson;
  final int dayNumber;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this day?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(bibleStudyLessonDeleteViewModelProvider(lesson.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      bibleStudyLessonDeleteViewModelProvider(
        lesson.id,
      ).select((state) => state.isLoading),
    );
    final bool hasScripture = lesson.scriptureReference?.isNotEmpty == true;

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.bibleStudyLessonEdit(courseId, lesson.id),
        extra: lesson,
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surfaceContainerHighest,
            ),
            alignment: Alignment.center,
            child: Text('$dayNumber', style: textTheme.labelSmall),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Day $dayNumber',
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  hasScripture
                      ? 'Devotional + ${lesson.scriptureReference}'
                      : 'Devotional',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isDeleting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _confirmDelete(context, ref),
            ),
        ],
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
