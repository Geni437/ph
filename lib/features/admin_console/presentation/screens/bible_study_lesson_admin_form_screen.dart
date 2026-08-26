import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../bible_study/domain/entities/bible_study_lesson.dart';
import '../providers/admin_bible_study_provider.dart';
import '../widgets/bible_study_lesson_admin_form.dart';

/// Derives `dayNumber`/`sortOrder` from the course's existing days rather
/// than taking them as route params — a new day always appends after the
/// last one; an existing day keeps the position it already has. Watches
/// `adminBibleStudyLessonsProvider` itself instead of threading the list
/// through `extra`, since the lessons list screen already has it loaded.
class BibleStudyLessonAdminFormScreen extends ConsumerWidget {
  const BibleStudyLessonAdminFormScreen({
    required this.courseId,
    this.existingLesson,
    super.key,
  });

  final String courseId;
  final BibleStudyLesson? existingLesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isEditing = existingLesson != null;
    final List<BibleStudyLesson> courseDays =
        (ref.watch(adminBibleStudyLessonsProvider).value ?? const [])
            .where((lesson) => lesson.courseId == courseId)
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final int dayNumber;
    final int sortOrder;
    final BibleStudyLesson? existing = existingLesson;
    if (existing != null) {
      final int index = courseDays.indexWhere((l) => l.id == existing.id);
      dayNumber = (index == -1 ? courseDays.length - 1 : index) + 1;
      sortOrder = existing.sortOrder;
    } else {
      dayNumber = courseDays.length + 1;
      sortOrder = courseDays.isEmpty
          ? 0
          : courseDays.last.sortOrder + 1;
    }

    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Day $dayNumber' : 'New Day $dayNumber',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: BibleStudyLessonAdminForm(
              courseId: courseId,
              existingLesson: existingLesson,
              dayNumber: dayNumber,
              sortOrder: sortOrder,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
