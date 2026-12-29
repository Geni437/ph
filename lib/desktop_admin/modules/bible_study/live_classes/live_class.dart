/// A class's place in its life: set up, on air, over, or called off.
enum AdminClassStatus { scheduled, live, ended, cancelled }

/// One row of `bible_study_live_classes`: a live class the teacher runs from
/// this app for one day of a course, watched in Prayer Watch.
class AdminLiveClass {
  const AdminLiveClass({
    required this.id,
    required this.courseId,
    required this.lessonId,
    required this.title,
    required this.startsAt,
    required this.minutes,
    required this.status,
    this.teacherId,
  });

  factory AdminLiveClass.fromRow(Map<String, dynamic> row) {
    final String raw = row['status'] as String;
    final AdminClassStatus status = AdminClassStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => throw FormatException('Unknown class status: $raw'),
    );
    return AdminLiveClass(
      id: row['id'] as String,
      courseId: row['course_id'] as String,
      lessonId: row['lesson_id'] as String,
      title: row['title'] as String,
      startsAt: DateTime.parse(row['starts_at'] as String),
      minutes: (row['minutes'] as num).toInt(),
      status: status,
      teacherId: row['teacher_id'] as String?,
    );
  }

  final String id;
  final String courseId;
  final String lessonId;
  final String title;
  final DateTime startsAt;
  final int minutes;
  final AdminClassStatus status;
  final String? teacherId;

  DateTime get endsAt => startsAt.add(Duration(minutes: minutes));

  /// The relay stream key, the same rule as the API's `classStreamKey`.
  String get streamKey => 'class-${id.replaceAll('-', '').substring(0, 12)}';
}
