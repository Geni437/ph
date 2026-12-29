import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_bible_study_provider.dart';
import '../../../features/admin_console/presentation/providers/bible_study_course_delete_view_model.dart';
import '../../../features/admin_console/presentation/providers/bible_study_lesson_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/bible_study_course_admin_form.dart';
import '../../../features/admin_console/presentation/widgets/bible_study_lesson_admin_form.dart';
import '../../../features/bible_study/domain/entities/bible_study_course.dart';
import '../../../features/bible_study/domain/entities/bible_study_lesson.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_status_chip.dart';
import '../../widgets/admin_form_dialog.dart';
import 'live_classes/classroom_window.dart';
import 'live_classes/live_classes_panel.dart';
import 'live_classes/live_classes_providers.dart';
import 'resources/resources_panel.dart';
import 'resources/resources_providers.dart';

/// Master-detail: courses on the left, the selected course's days on the
/// right — a genuinely different shape from every other content module,
/// since a lesson only ever makes sense in the context of one course.
/// Reuses [BibleStudyCourseAdminForm]/[BibleStudyLessonAdminForm]
/// unchanged, including the day-numbering derivation mobile's
/// `BibleStudyLessonAdminFormScreen` established.
class BibleStudyDesktopScreen extends ConsumerStatefulWidget {
  const BibleStudyDesktopScreen({super.key});

  @override
  ConsumerState<BibleStudyDesktopScreen> createState() => _BibleStudyDesktopScreenState();
}

class _BibleStudyDesktopScreenState extends ConsumerState<BibleStudyDesktopScreen> {
  String? _selectedCourseId;

  Future<void> _openCourseForm({BibleStudyCourse? existingCourse}) {
    return showAdminFormDialog(
      context: context,
      title: existingCourse == null ? 'New Course' : 'Edit Course',
      child: BibleStudyCourseAdminForm(
        existingCourse: existingCourse,
        onSaved: () => Navigator.of(context).pop(),
        onCreated: (course) {
          Navigator.of(context).pop();
          setState(() => _selectedCourseId = course.id);
        },
      ),
    );
  }

  Future<void> _deleteCourse(String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this course?',
      message: 'Every day and resource in it will be deleted too. This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    // Files live outside the database (bucket PDFs, media server audio and
    // video). Note them, delete the course (its rows cascade), and only then
    // remove the files, so a failed delete leaves everything working.
    final resources = ref.read(resourcesRepositoryProvider);
    final rows = await resources.forCourse(id);
    final viewModel = bibleStudyCourseDeleteViewModelProvider(id);
    // Held open so the result is still there to read once delete() ends.
    final sub = ref.listenManual(viewModel, (_, _) {});
    try {
      await ref.read(viewModel.notifier).delete();
      if (sub.read().hasError) return;
    } finally {
      sub.close();
    }
    await resources.removeFiles(rows);
    if (mounted && _selectedCourseId == id) setState(() => _selectedCourseId = null);
  }

  Future<void> _openLessonForm(
    String courseId,
    List<BibleStudyLesson> courseDays, {
    BibleStudyLesson? existingLesson,
  }) {
    final int dayNumber;
    final int sortOrder;
    if (existingLesson != null) {
      final int index = courseDays.indexWhere((l) => l.id == existingLesson.id);
      dayNumber = (index == -1 ? courseDays.length - 1 : index) + 1;
      sortOrder = existingLesson.sortOrder;
    } else {
      dayNumber = courseDays.length + 1;
      sortOrder = courseDays.isEmpty ? 0 : courseDays.last.sortOrder + 1;
    }

    return showAdminFormDialog(
      context: context,
      title: existingLesson == null ? 'New Day $dayNumber' : 'Edit Day $dayNumber',
      child: BibleStudyLessonAdminForm(
        courseId: courseId,
        existingLesson: existingLesson,
        dayNumber: dayNumber,
        sortOrder: sortOrder,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _deleteLesson(String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this day?',
      message: 'Its resources will be deleted too. This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    final resources = ref.read(resourcesRepositoryProvider);
    final rows = await resources.forLesson(id);
    final viewModel = bibleStudyLessonDeleteViewModelProvider(id);
    // Held open so the result is still there to read once delete() ends.
    final sub = ref.listenManual(viewModel, (_, _) {});
    try {
      await ref.read(viewModel.notifier).delete();
      if (sub.read().hasError) return;
    } finally {
      sub.close();
    }
    await resources.removeFiles(rows);
  }

  @override
  Widget build(BuildContext context) {
    final asyncCourses = ref.watch(adminBibleStudyCoursesProvider);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 340,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Courses',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    // Secondary to "Add day": one filled button per screen.
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New course'),
                      onPressed: _openCourseForm,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: asyncCourses.when(
                    data: (courses) {
                      if (courses.isEmpty) {
                        return const Center(child: Text('No courses yet.'));
                      }
                      // Open the first course rather than an empty right side.
                      if (_selectedCourseId == null) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && _selectedCourseId == null)
                            setState(() => _selectedCourseId = courses.first.id);
                        });
                      }
                      return ListView(
                        children: [
                          for (final course in courses)
                            _CourseRow(
                              title: course.title,
                              published: course.isPublished,
                              selected: course.id == _selectedCourseId,
                              onTap: () => setState(() => _selectedCourseId = course.id),
                              menu: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    unawaited(
                                      _openCourseForm(existingCourse: course),
                                    );
                                  } else if (value == 'delete') {
                                    unawaited(_deleteCourse(course.id));
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) => const Center(child: Text("Couldn't load courses.")),
                  ),
                ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: _selectedCourseId == null
              ? const Center(child: Text('Choose a course to see and edit its days.'))
              : _DaysPanel(
                  courseId: _selectedCourseId!,
                  courseTitle: asyncCourses.value
                      ?.where((c) => c.id == _selectedCourseId)
                      .map((c) => c.title)
                      .firstOrNull,
                  onAddDay: _openLessonForm,
                  onEditDay: _openLessonForm,
                  onDeleteDay: _deleteLesson,
                ),
        ),
      ],
    );
  }
}

class _DaysPanel extends ConsumerWidget {
  const _DaysPanel({
    required this.courseId,
    required this.courseTitle,
    required this.onAddDay,
    required this.onEditDay,
    required this.onDeleteDay,
  });

  final String courseId;
  final String? courseTitle;
  final Future<void> Function(
    String courseId,
    List<BibleStudyLesson> courseDays, {
    BibleStudyLesson? existingLesson,
  })
  onAddDay;
  final Future<void> Function(
    String courseId,
    List<BibleStudyLesson> courseDays, {
    BibleStudyLesson? existingLesson,
  })
  onEditDay;
  final Future<void> Function(String id) onDeleteDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLessons = ref.watch(adminBibleStudyLessonsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: asyncLessons.when(
        data: (allLessons) {
          final List<BibleStudyLesson> days = allLessons.where((l) => l.courseId == courseId).toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

          final Widget daysTable = AdminDataTable<BibleStudyLesson>(
            rows: days,
            rowId: (l) => l.id,
            onRowTap: (l) => onEditDay(courseId, days, existingLesson: l),
            emptyMessage: 'No days yet. Add day 1 to get started.',
            actions: [
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add day'),
                onPressed: () => onAddDay(courseId, days),
              ),
            ],
            columns: [
              DataTableColumnSpec<BibleStudyLesson>(
                label: 'Day',
                flex: 0,
                cellBuilder: (l) => Text('${days.indexOf(l) + 1}'),
              ),
              DataTableColumnSpec<BibleStudyLesson>(
                label: 'Title',
                cellBuilder: (l) => Text(l.title),
              ),
              DataTableColumnSpec<BibleStudyLesson>(
                label: 'Scripture',
                cellBuilder: (l) => Text(l.scriptureReference ?? '—'),
              ),
              DataTableColumnSpec<BibleStudyLesson>(
                label: '',
                cellBuilder: (l) => RowDeleteButton(onPressed: () => onDeleteDay(l.id)),
              ),
            ],
          );

          // Days, Resources and Live classes of one course. Resources and
          // classes are for the Prayer Watch app's Academy, not the member app.
          return DefaultTabController(
            key: ValueKey<String>(courseId),
            length: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  courseTitle ?? 'Course',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [
                    Tab(text: 'Days'),
                    Tab(text: 'Resources'),
                    Tab(text: 'Live classes'),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: TabBarView(
                    children: [
                      daysTable,
                      ResourcesPanel(courseId: courseId, days: days),
                      LiveClassesPanel(
                        courseId: courseId,
                        days: days,
                        onOpenClassroom: (c) async {
                          final int i = days.indexWhere((d) => d.id == c.lessonId);
                          await openClassroomWindow(context, c, i == -1 ? 'A day' : 'Day ${i + 1}');
                          ref.invalidate(courseLiveClassesProvider(courseId));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => const Center(child: Text("Couldn't load days.")),
      ),
    );
  }
}

/// One course in the list: title (two lines at most), a status chip, and the
/// edit/delete menu. The selected course is a filled olive pill.
class _CourseRow extends StatelessWidget {
  const _CourseRow({
    required this.title,
    required this.published,
    required this.selected,
    required this.onTap,
    required this.menu,
  });

  final String title;
  final bool published;
  final bool selected;
  final VoidCallback onTap;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color chip = published
        ? (dark ? AppColors.statusUpDark : AppColors.statusUpLight)
        : (dark ? AppColors.statusWaitDark : AppColors.statusWaitLight);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, 0, AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? scheme.onPrimaryContainer : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: chip.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          published ? 'Published' : 'Draft',
                          style: text.labelSmall?.copyWith(color: chip, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                menu,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
