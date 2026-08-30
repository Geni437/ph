import 'package:freezed_annotation/freezed_annotation.dart';

part 'bible_study_course.freezed.dart';

/// The shared, admin-managed catalog of courses — same
/// authenticated-read/admin-write shape as `GrowthHabit`.
@freezed
sealed class BibleStudyCourse with _$BibleStudyCourse {
  const factory BibleStudyCourse({
    required String id,
    required String title,
    String? description,
    String? imageUrl,
    @Default(0) int sortOrder,
    @Default(false) bool isPublished,
  }) = _BibleStudyCourse;
}
