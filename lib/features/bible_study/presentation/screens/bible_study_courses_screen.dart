import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/checklist_item.dart';
import '../../../../core/widgets/overline_text.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../domain/entities/bible_study_course.dart';
import '../../domain/entities/bible_study_lesson.dart';
import '../../domain/entities/course_progress.dart';
import '../providers/bible_study_courses_provider.dart';
import '../providers/bible_study_lessons_provider.dart';
import '../providers/course_progress_provider.dart';
import '../providers/lesson_completion_view_model.dart';
import '../providers/my_completed_lesson_ids_provider.dart';
import '../providers/plan_checklist_provider.dart';
import 'lesson_step_args.dart';

/// Plans — per design-handoff/DESIGN_SPEC.md §5.4: the in-progress plan
/// hero, today's devotion card, a 4-item daily checklist, and a
/// "Discover plans" grid.
class BibleStudyCoursesScreen extends ConsumerWidget {
  const BibleStudyCoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final asyncCourses = ref.watch(bibleStudyCoursesProvider);
    final asyncLessons = ref.watch(bibleStudyLessonsProvider);
    final List<CourseProgress> progress = ref.watch(courseProgressProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: asyncCourses.when(
          data: (courses) {
            if (courses.isEmpty) {
              return const _EmptyState(message: 'No plans available yet.');
            }
            return asyncLessons.when(
              data: (allLessons) {
                final CourseProgress current =
                    progress.where((p) => p.completedLessons < p.totalLessons).firstOrNull ??
                    progress.firstOrNull ??
                    CourseProgress(course: courses.first, totalLessons: 0, completedLessons: 0);
                final List<BibleStudyLesson> courseLessons =
                    allLessons.where((l) => l.courseId == current.course.id).toList()
                      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
                final int dayIndex = current.completedLessons.clamp(
                  0,
                  courseLessons.isEmpty ? 0 : courseLessons.length - 1,
                );
                final BibleStudyLesson? today = courseLessons.isEmpty ? null : courseLessons[dayIndex];

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xxxl,
                    AppSpacing.lg,
                    AppSpacing.massive,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Study Plans', style: Theme.of(context).textTheme.headlineLarge),
                      const SizedBox(height: AppSpacing.xxl),
                      _PlanHeroCard(progress: current),
                      const SizedBox(height: AppSpacing.xxl),
                      if (today != null)
                        _TodaysDevotionCard(
                          course: current.course,
                          lesson: today,
                          dayNumber: dayIndex + 1,
                          totalDays: courseLessons.length,
                        ),
                      const SizedBox(height: AppSpacing.xxl),
                      if (today != null)
                        _TodayChecklist(
                          course: current.course,
                          lesson: today,
                          dayNumber: dayIndex + 1,
                          totalDays: courseLessons.length,
                        ),
                      const SizedBox(height: AppSpacing.xxl),
                      Text('Discover plans', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.md),
                      _DiscoverGrid(
                        courses: courses.where((c) => c.id != current.course.id).toList(),
                        progress: progress,
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => const _EmptyState(message: "Couldn't load lessons."),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _EmptyState(
            message: "Couldn't load plans.",
            onRetry: () => ref.invalidate(bibleStudyCoursesProvider),
          ),
        ),
      ),
    );
  }
}

/// The member's current plan: cover image (or the brand gradient), title
/// and how far they are, on one card.
class _PlanHeroCard extends StatelessWidget {
  const _PlanHeroCard({required this.progress});

  final CourseProgress progress;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final int done = progress.completedLessons;
    final int total = progress.totalLessons;
    final double fraction = total == 0 ? 0 : (done / total).clamp(0.0, 1.0);
    final String status = total == 0
        ? 'Days coming soon'
        : (done == 0
              ? '$total days · not started'
              : (done >= total ? 'Finished · $total days' : 'Day $done of $total done'));
    final String? image = progress.course.imageUrl;
    const Color ink = AppColors.darkText;

    return ClipRRect(
      borderRadius: AppRadii.cardRadius,
      child: Stack(
        children: [
          Positioned.fill(
            child: (image != null && image.isNotEmpty)
                ? Image.network(image, fit: BoxFit.cover, errorBuilder: (context, error, stack) => const SizedBox())
                : DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: dark ? AppColors.sanctuaryGradientDark : AppColors.sanctuaryGradient,
                    ),
                    child: Align(
                      alignment: const Alignment(1.15, -1.3),
                      child: Opacity(
                        opacity: 0.18,
                        child: Image.asset('assets/branding/awaken_logo_foreground.png', width: 170, height: 170),
                      ),
                    ),
                  ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x14000000), Color(0x8C000000)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xxxl + AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  progress.course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.headlineSmall?.copyWith(color: ink, fontSize: 24, height: 1.2),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(status, style: text.bodyMedium?.copyWith(color: ink.withValues(alpha: 0.88))),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: AppRadii.pillRadius,
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 6,
                    backgroundColor: ink.withValues(alpha: 0.25),
                    color: AppColors.railAccent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodaysDevotionCard extends StatelessWidget {
  const _TodaysDevotionCard({
    required this.course,
    required this.lesson,
    required this.dayNumber,
    required this.totalDays,
  });

  final BibleStudyCourse course;
  final BibleStudyLesson lesson;
  final int dayNumber;
  final int totalDays;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String preview = lesson.body.length > 220 ? '${lesson.body.substring(0, 220).trim()}…' : lesson.body;
    final LessonStepArgs args = LessonStepArgs(
      course: course,
      lesson: lesson,
      dayNumber: dayNumber,
      totalDays: totalDays,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.heroPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.heroRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const OverlineText("Today's devotion"),
          const SizedBox(height: AppSpacing.sm),
          Text(
            lesson.title,
            style: GoogleFonts.fraunces(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              height: 1.2,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            preview,
            style: GoogleFonts.fraunces(
              fontSize: 16,
              height: 1.6,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: PremiumButton(
                  label: 'Read now',
                  onPressed: () => context.push(
                    AppRoutes.bibleStudyLesson(course.id, lesson.id),
                    extra: args,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: PremiumButton(
                  label: 'Listen',
                  variant: PremiumButtonVariant.tertiary,
                  onPressed: () => context.push(
                    AppRoutes.bibleStudyLesson(course.id, lesson.id),
                    extra: args,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayChecklist extends ConsumerWidget {
  const _TodayChecklist({
    required this.course,
    required this.lesson,
    required this.dayNumber,
    required this.totalDays,
  });

  final BibleStudyCourse course;
  final BibleStudyLesson lesson;
  final int dayNumber;
  final int totalDays;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Set<String> completedIds = ref.watch(myCompletedLessonIdsProvider).value ?? const {};
    final bool lessonDone = completedIds.contains(lesson.id);
    final bool reflectDone = ref.watch(planChecklistStepProvider(lesson.id, 'reflect'));
    final bool prayDone = ref.watch(planChecklistStepProvider(lesson.id, 'pray'));
    final bool hasScripture = lesson.scriptureReference?.isNotEmpty == true;
    final LessonStepArgs args = LessonStepArgs(
      course: course,
      lesson: lesson,
      dayNumber: dayNumber,
      totalDays: totalDays,
    );

    final int doneCount = [
      lessonDone,
      hasScripture && lessonDone,
      reflectDone,
      prayDone,
    ].where((d) => d).length;
    final int stepCount = hasScripture ? 4 : 3;
    final bool allDone = doneCount >= stepCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Today · Day $dayNumber',
                style: Theme.of(context).textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$doneCount of $stepCount done',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (allDone)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: AppRadii.inputRadius,
              border: Border.all(color: scheme.secondary),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.circleCheck, size: 20, color: scheme.secondary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Day $dayNumber complete — see you tomorrow',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        _ChecklistCard(
          child: ChecklistItem(
            kind: 'Devotional',
            title: lesson.title,
            meta: '5 min read · or listen',
            done: lessonDone,
            onTap: () => context.push(
              AppRoutes.bibleStudyLesson(course.id, lesson.id),
              extra: args,
            ),
          ),
        ),
        if (hasScripture)
          _ChecklistCard(
            child: ChecklistItem(
              kind: 'Scripture',
              title: lesson.scriptureReference!,
              meta: 'Opens in the Bible · works offline',
              done: lessonDone,
              onTap: () => context.push(
                AppRoutes.bibleStudyScripture(course.id, lesson.id),
                extra: args,
              ),
            ),
          ),
        _ChecklistCard(
          child: ChecklistItem(
            kind: 'Reflect',
            title: 'Where do you feel most disconnected this week?',
            meta: 'Private journal',
            done: reflectDone,
            onTap: () => ref.read(planChecklistStepProvider(lesson.id, 'reflect').notifier).toggle(),
          ),
        ),
        _ChecklistCard(
          child: ChecklistItem(
            kind: 'Pray',
            title: 'Guided prayer',
            meta: '3 min audio',
            done: prayDone,
            onTap: () => ref.read(planChecklistStepProvider(lesson.id, 'pray').notifier).toggle(),
          ),
        ),
        if (!lessonDone)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: PremiumButton(
              label: 'Mark Day $dayNumber complete',
              onPressed: () =>
                  ref.read(lessonCompletionViewModelProvider(lesson.id).notifier).setCompleted(completed: true),
            ),
          ),
      ],
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: AppRadii.cardSmRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: child,
      ),
    );
  }
}

class _DiscoverGrid extends StatelessWidget {
  const _DiscoverGrid({required this.courses, required this.progress});

  final List<BibleStudyCourse> courses;
  final List<CourseProgress> progress;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (courses.isEmpty) {
      return Text(
        'No other plans yet.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final course in courses)
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - AppSpacing.lg * 2 - AppSpacing.sm) / 2,
            child: _DiscoverTile(
              course: course,
              progress: progress.where((p) => p.course.id == course.id).firstOrNull,
            ),
          ),
      ],
    );
  }
}

class _DiscoverTile extends StatelessWidget {
  const _DiscoverTile({required this.course, required this.progress});

  final BibleStudyCourse course;
  final CourseProgress? progress;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool started = (progress?.completedLessons ?? 0) > 0;
    final int totalLessons = progress?.totalLessons ?? 0;

    return InkWell(
      onTap: () => context.push(
        AppRoutes.bibleStudyCourse(course.id),
        extra: course,
      ),
      borderRadius: AppRadii.cardRadius,
      child: Container(
        height: 132,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: AppRadii.cardRadius,
          border: Border.all(
            color: started ? scheme.primary : scheme.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (totalLessons > 0)
                  Text(
                    '$totalLessons DAYS',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.tertiary,
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: started ? scheme.primary : scheme.onSurface.withValues(alpha: 0.08),
                    borderRadius: AppRadii.pillRadius,
                  ),
                  child: Text(
                    started ? 'Added ✓' : '+ Start',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: started ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              course.title,
              style: GoogleFonts.fraunces(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.15,
                color: scheme.onSurface,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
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
