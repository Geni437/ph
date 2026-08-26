import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../bible_study/domain/entities/bible_study_course.dart';
import '../widgets/bible_study_course_admin_form.dart';

class BibleStudyCourseAdminFormScreen extends StatelessWidget {
  const BibleStudyCourseAdminFormScreen({this.existingCourse, super.key});

  final BibleStudyCourse? existingCourse;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingCourse != null;
    return Scaffold(
      appBar: PremiumAppBar(title: isEditing ? 'Edit Course' : 'New Course'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: BibleStudyCourseAdminForm(
              existingCourse: existingCourse,
              onSaved: () => context.pop(),
              onCreated: (course) => context.pushReplacement(
                AdminRoutes.bibleStudyLessons(course.id),
                extra: course,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
