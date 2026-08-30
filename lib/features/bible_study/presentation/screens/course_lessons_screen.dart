import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/bible_study_course.dart';
import '../../domain/entities/bible_study_lesson.dart';
import '../providers/bible_study_lessons_provider.dart';
import '../providers/my_completed_lesson_ids_provider.dart';
import '../widgets/lesson_day_picker.dart';
import 'lesson_step_args.dart';

/// The plan-detail screen: a day-picker strip, and the current (or
/// selected) day's two steps — Devotional then Scripture — per the
/// 2026-08-17 design-token handoff. [course] arrives via go_router
/// `extra` from the courses screen, which already has it in memory,
/// the same pattern `DreamEntryFormScreen`/`TestimonyFormScreen`
/// established.
class CourseLessonsScreen extends ConsumerStatefulWidget {
  const CourseLessonsScreen({required this.course, super.key});

  final BibleStudyCourse course;

  @override
  ConsumerState<CourseLessonsScreen> createState() =>
      _CourseLessonsScreenState();
}

class _CourseLessonsScreenState extends ConsumerState<CourseLessonsScreen> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final asyncLessons = ref.watch(bibleStudyLessonsProvider);
    final Set<String> completedIds =
        ref.watch(myCompletedLessonIdsProvider).value ?? const {};

    return PremiumScaffold(
      title: widget.course.title,
      body: asyncLessons.when(
        data: (allLessons) {
          final List<BibleStudyLesson> lessons =
              allLessons
                  .where((lesson) => lesson.courseId == widget.course.id)
                  .toList()
                ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          if (lessons.isEmpty) {
            return const _EmptyState(
              message: 'No lessons in this course yet.',
            );
          }

          final int currentIndex = lessons.indexWhere(
            (lesson) => !completedIds.contains(lesson.id),
          );
          final int effectiveCurrent = currentIndex == -1
              ? lessons.length - 1
              : currentIndex;
          final int selected = (_selectedIndex ?? effectiveCurrent).clamp(
            0,
            lessons.length - 1,
          );
          final BibleStudyLesson selectedLesson = lessons[selected];
          final LessonStepArgs args = LessonStepArgs(
            course: widget.course,
            lesson: selectedLesson,
            dayNumber: selected + 1,
            totalDays: lessons.length,
          );

          return SafeArea(
            child: MaxWidthCenter(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Day ${selected + 1} of ${lessons.length}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _CoverBanner(imageUrl: widget.course.imageUrl),
                    const SizedBox(height: AppSpacing.lg),
                    LessonDayPicker(
                      lessons: lessons,
                      completedIds: completedIds,
                      onSelect: (lesson) => setState(
                        () => _selectedIndex = lessons.indexOf(lesson),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _StepList(
                      args: args,
                      hasScripture:
                          selectedLesson.scriptureReference?.isNotEmpty ==
                          true,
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

class _CoverBanner extends StatelessWidget {
  const _CoverBanner({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? url = imageUrl;

    return ClipRRect(
      borderRadius: AppRadii.lgRadius,
      child: Container(
        height: 130,
        width: double.infinity,
        color: scheme.secondaryContainer,
        alignment: Alignment.center,
        child: url == null
            ? Icon(
                Icons.menu_book_outlined,
                size: 40,
                color: scheme.onSecondaryContainer,
              )
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 130,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                errorWidget: (context, url, error) => Icon(
                  Icons.menu_book_outlined,
                  size: 40,
                  color: scheme.onSecondaryContainer,
                ),
              ),
      ),
    );
  }
}

class _StepList extends StatelessWidget {
  const _StepList({required this.args, required this.hasScripture});

  final LessonStepArgs args;
  final bool hasScripture;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.lgRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _StepRow(
            number: 1,
            label: 'Devotional',
            trailing: const Text('Start Reading'),
            showDivider: hasScripture,
            onTap: () => context.push(
              AppRoutes.bibleStudyLesson(args.course.id, args.lesson.id),
              extra: args,
            ),
          ),
          if (hasScripture)
            _StepRow(
              number: 2,
              label: args.lesson.scriptureReference!.toUpperCase(),
              trailing: null,
              showDivider: false,
              onTap: () => context.push(
                AppRoutes.bibleStudyScripture(
                  args.course.id,
                  args.lesson.id,
                ),
                extra: args,
              ),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.label,
    required this.trailing,
    required this.showDivider,
    required this.onTap,
  });

  final int number;
  final String label;
  final Widget? trailing;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: scheme.outlineVariant))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.surfaceContainerHighest,
              ),
              alignment: Alignment.center,
              child: Text('$number', style: textTheme.labelSmall),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(label, style: textTheme.bodyLarge)),
            if (trailing != null) ...[
              OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: scheme.outline),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.mdRadius,
                  ),
                ),
                child: trailing,
              ),
            ] else
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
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
