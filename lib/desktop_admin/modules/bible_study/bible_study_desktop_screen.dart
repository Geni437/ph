import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../widgets/admin_form_dialog.dart';

/// Master-detail: courses on the left, the selected course's days on the
/// right — a genuinely different shape from every other content module,
/// since a lesson only ever makes sense in the context of one course.
/// Reuses [BibleStudyCourseAdminForm]/[BibleStudyLessonAdminForm]
/// unchanged, including the day-numbering derivation mobile's
/// `BibleStudyLessonAdminFormScreen` established.
class BibleStudyDesktopScreen extends ConsumerStatefulWidget {
  const BibleStudyDesktopScreen({super.key});

  @override
  ConsumerState<BibleStudyDesktopScreen> createState() =>
      _BibleStudyDesktopScreenState();
}

class _BibleStudyDesktopScreenState
    extends ConsumerState<BibleStudyDesktopScreen> {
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
      message: 'Every day in it will be deleted too. This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(bibleStudyCourseDeleteViewModelProvider(id).notifier).delete();
    if (_selectedCourseId == id) setState(() => _selectedCourseId = null);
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
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(bibleStudyLessonDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context) {
    final asyncCourses = ref.watch(adminBibleStudyCoursesProvider);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 320,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Courses',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Add Course',
                      icon: const Icon(Icons.add),
                      onPressed: _openCourseForm,
                    ),
                  ],
                ),
                Expanded(
                  child: asyncCourses.when(
                    data: (courses) {
                      if (courses.isEmpty) {
                        return const Center(child: Text('No courses yet.'));
                      }
                      return ListView(
                        children: [
                          for (final course in courses)
                            ListTile(
                              title: Text(course.title),
                              subtitle: Text(
                                course.isPublished ? 'Published' : 'Draft',
                              ),
                              selected: course.id == _selectedCourseId,
                              onTap: () =>
                                  setState(() => _selectedCourseId = course.id),
                              trailing: PopupMenuButton<String>(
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
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) =>
                        const Center(child: Text("Couldn't load courses.")),
                  ),
                ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: _selectedCourseId == null
              ? const Center(child: Text('Select a course to see its days.'))
              : _DaysPanel(
                  courseId: _selectedCourseId!,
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
    required this.onAddDay,
    required this.onEditDay,
    required this.onDeleteDay,
  });

  final String courseId;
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
          final List<BibleStudyLesson> days =
              allLessons.where((l) => l.courseId == courseId).toList()
                ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Days', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  FilledButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Add Day'),
                    onPressed: () => onAddDay(courseId, days),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: AdminDataTable<BibleStudyLesson>(
                  rows: days,
                  rowId: (l) => l.id,
                  onRowTap: (l) => onEditDay(courseId, days, existingLesson: l),
                  emptyMessage: 'No days yet. Add Day 1 to get started.',
                  columns: [
                    DataTableColumnSpec<BibleStudyLesson>(
                      label: 'Day',
                      cellBuilder: (l) =>
                          Text('${days.indexOf(l) + 1}'),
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
                      cellBuilder: (l) => IconButton(
                        tooltip: 'Delete',
                        icon: Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        onPressed: () => onDeleteDay(l.id),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            const Center(child: Text("Couldn't load days.")),
      ),
    );
  }
}
