import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/course_progress.dart';
import '../providers/bible_study_courses_provider.dart';
import '../providers/course_progress_provider.dart';
import '../widgets/bible_study_course_tile.dart';

/// The dashboard tile's destination — a list of course-progress tiles.
/// No compose/submit screen is needed this phase, since a member isn't
/// creating content, just working through an existing catalog — the
/// same reasoning `GrowthTrackerScreen` used.
class BibleStudyCoursesScreen extends ConsumerWidget {
  const BibleStudyCoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCourses = ref.watch(bibleStudyCoursesProvider);
    final List<CourseProgress> progress = ref.watch(courseProgressProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Bible Study Academy'),
      body: asyncCourses.when(
        data: (courses) {
          if (courses.isEmpty) {
            return const _EmptyState(message: 'No courses available yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: progress.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final CourseProgress courseProgress = progress[index];
                return BibleStudyCourseTile(
                  progress: courseProgress,
                  onTap: () => context.push(
                    AppRoutes.bibleStudyCourse(courseProgress.course.id),
                    extra: courseProgress.course,
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load courses.",
          onRetry: () => ref.invalidate(bibleStudyCoursesProvider),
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
