import 'package:supabase_flutter/supabase_flutter.dart';

import 'live_class.dart';

/// Admin reads and writes of a course's live classes. Going live and ending
/// are set by the API when the teacher starts or ends the class.
class LiveClassesRepository {
  LiveClassesRepository(this._client);

  static const String _table = 'bible_study_live_classes';
  final SupabaseClient _client;

  /// The signed-in admin's token, for the class room on the media server.
  String? get accessToken => _client.auth.currentSession?.accessToken;

  Future<List<AdminLiveClass>> list(String courseId) async {
    final List<Map<String, dynamic>> rows =
        await _client.from(_table).select().eq('course_id', courseId).order('starts_at', ascending: true);
    return rows.map(AdminLiveClass.fromRow).toList();
  }

  Future<AdminLiveClass> create({
    required String courseId,
    required String lessonId,
    required String title,
    required DateTime startsAt,
    required int minutes,
  }) async {
    final Map<String, dynamic> row = await _client.from(_table).insert({
      'course_id': courseId,
      'lesson_id': lessonId,
      'title': title.trim(),
      'starts_at': startsAt.toUtc().toIso8601String(),
      'minutes': minutes,
      'teacher_id': _client.auth.currentUser?.id,
      'status': AdminClassStatus.scheduled.name,
    }).select().single();
    return AdminLiveClass.fromRow(row);
  }

  Future<void> update(
    String id, {
    required String lessonId,
    required String title,
    required DateTime startsAt,
    required int minutes,
  }) async {
    await _client.from(_table).update({
      'lesson_id': lessonId,
      'title': title.trim(),
      'starts_at': startsAt.toUtc().toIso8601String(),
      'minutes': minutes,
    }).eq('id', id);
  }

  /// Marks the class on air or over, with this app's own (always fresh)
  /// sign-in; the media server writes the same as a fallback.
  Future<void> markStatus(String id, AdminClassStatus status) async {
    final String at = DateTime.now().toUtc().toIso8601String();
    await _client.from(_table).update(status == AdminClassStatus.live
        ? {'status': 'live', 'started_at': at, 'ended_at': null}
        : {'status': status.name, 'ended_at': at}).eq('id', id);
  }

  Future<void> cancel(String id) async {
    await _client.from(_table).update({'status': AdminClassStatus.cancelled.name}).eq('id', id);
  }
}
