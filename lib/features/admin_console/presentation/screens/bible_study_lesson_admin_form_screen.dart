import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../bible_study/domain/entities/bible_study_lesson.dart';
import '../widgets/bible_study_lesson_admin_form.dart';

class BibleStudyLessonAdminFormScreen extends StatelessWidget {
  const BibleStudyLessonAdminFormScreen({
    required this.courseId,
    this.existingLesson,
    super.key,
  });

  final String courseId;
  final BibleStudyLesson? existingLesson;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingLesson != null;
    return Scaffold(
      appBar: PremiumAppBar(title: isEditing ? 'Edit Lesson' : 'New Lesson'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: BibleStudyLessonAdminForm(
              courseId: courseId,
              existingLesson: existingLesson,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
