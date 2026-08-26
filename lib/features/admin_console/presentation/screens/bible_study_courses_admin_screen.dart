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
import '../providers/admin_bible_study_provider.dart';
import '../providers/bible_study_course_delete_view_model.dart';

/// Every course — tapping one drills into its lessons
/// (`BibleStudyLessonsAdminScreen`), the same "list, then drill into a
/// sub-list" shape the member-facing `bible_study` feature already uses.
class BibleStudyCoursesAdminScreen extends ConsumerWidget {
  const BibleStudyCoursesAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCourses = ref.watch(adminBibleStudyCoursesProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Bible Study',
        actions: [
          IconButton(
            tooltip: 'Add Course',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AdminRoutes.bibleStudyCourseNew),
          ),
        ],
      ),
      body: asyncCourses.when(
        data: (courses) {
          if (courses.isEmpty) {
            return const _EmptyState(message: 'No courses yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: courses.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) => _CourseTile(course: courses[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load courses.",
          onRetry: () => ref.invalidate(adminBibleStudyCoursesProvider),
        ),
      ),
    );
  }
}

class _CourseTile extends ConsumerWidget {
  const _CourseTile({required this.course});

  final BibleStudyCourse course;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this course?',
      message:
          'This also deletes every lesson in this course. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(bibleStudyCourseDeleteViewModelProvider(course.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      bibleStudyCourseDeleteViewModelProvider(
        course.id,
      ).select((state) => state.isLoading),
    );

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.bibleStudyLessons(course.id),
        extra: course,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              course.title,
              style: textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: course.isPublished
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              course.isPublished ? 'Published' : 'Draft',
              style: textTheme.labelSmall?.copyWith(
                color: course.isPublished
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(
              AdminRoutes.bibleStudyCourseEdit(course.id),
              extra: course,
            ),
          ),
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
