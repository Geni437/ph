import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_study_lesson.freezed.dart';

/// One lesson within a course — same admin-managed catalog shape as
/// `BibleStudyCourse`, plus the actual content (`body`) a member reads.
@freezed
sealed class BibleStudyLesson with _$BibleStudyLesson {
  const factory BibleStudyLesson({
    required String id,
    required String courseId,
    required String title,
    required String body,
    required int sortOrder,
    String? scriptureReference,
  }) = _BibleStudyLesson;
}
