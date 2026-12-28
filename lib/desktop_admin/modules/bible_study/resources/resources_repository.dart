import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'bible_study_resource.dart';

/// Admin-side reads and writes of course resources, and cleanup of their
/// files (bucket PDFs, media server items) before a course or day is deleted.
class ResourcesRepository {
  ResourcesRepository(this._client, {Future<void> Function(String mediaId)? deleteMedia})
      : _deleteMedia = deleteMedia;

  static const String bucket = 'course-resources';
  static const String _table = 'bible_study_resources';
  static const int maxPdfBytes = 20 * 1024 * 1024;

  final SupabaseClient _client;
  final Future<void> Function(String mediaId)? _deleteMedia;

  Future<List<BibleStudyResource>> list(String courseId) async {
    final List<Map<String, dynamic>> rows = await _client
        .from(_table)
        .select()
        .eq('course_id', courseId)
        .order('sort_order', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(BibleStudyResource.fromRow).toList();
  }

  Future<BibleStudyResource> create({
    required String courseId,
    required ResourceKind kind,
    required String title,
    required String url,
    required int sortOrder,
    String? lessonId,
    String? mediaId,
    String? storagePath,
  }) async {
    final Map<String, dynamic> row = await _client.from(_table).insert({
      'course_id': courseId,
      'lesson_id': lessonId,
      'kind': kind.name,
      'title': title.trim(),
      'url': url,
      'media_id': mediaId,
      'storage_path': storagePath,
      'sort_order': sortOrder,
    }).select().single();
    return BibleStudyResource.fromRow(row);
  }

  Future<void> reorder(List<String> idsInOrder) async {
    for (int i = 0; i < idsInOrder.length; i++) {
      await _client.from(_table).update({'sort_order': i}).eq('id', idsInOrder[i]);
    }
  }

  /// Uploads a PDF and returns where it lives.
  Future<({String path, String url})> uploadPdf(String courseId, String fileName, Uint8List bytes) async {
    final String safe = fileName.replaceAll(RegExp('[^A-Za-z0-9._-]'), '_');
    final String path = '$courseId/${DateTime.now().millisecondsSinceEpoch}_$safe';
    await _client.storage.from(bucket).uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(contentType: 'application/pdf'),
        );
    return (path: path, url: _client.storage.from(bucket).getPublicUrl(path));
  }

  Future<void> delete(BibleStudyResource r) async {
    await _removeFiles([r]);
    await _client.from(_table).delete().eq('id', r.id);
  }

  /// A course's resources, read before it is deleted so their files can go
  /// after it. Empty when the read fails: a delete must not wait on it.
  Future<List<BibleStudyResource>> forCourse(String courseId) => _where('course_id', courseId);

  Future<List<BibleStudyResource>> forLesson(String lessonId) => _where('lesson_id', lessonId);

  Future<List<BibleStudyResource>> _where(String column, String value) async {
    try {
      final List<Map<String, dynamic>> rows = await _client.from(_table).select().eq(column, value);
      return rows.map(BibleStudyResource.fromRow).toList();
    } on Object catch (e) {
      debugPrint('Could not read resources for $column=$value: $e');
      return const [];
    }
  }

  Future<void> removeFiles(List<BibleStudyResource> items) => _removeFiles(items);

  /// Never throws: a file left behind must not block deleting its course.
  Future<void> _removeFiles(List<BibleStudyResource> items) async {
    final List<String> paths = [for (final r in items) if (r.storagePath != null) r.storagePath!];
    if (paths.isNotEmpty) {
      try {
        await _client.storage.from(bucket).remove(paths);
      } on Object catch (e) {
        debugPrint('Could not remove resource files $paths: $e');
      }
    }
    for (final r in items) {
      if (r.mediaId == null || _deleteMedia == null) continue;
      try {
        await _deleteMedia(r.mediaId!);
      } on Object catch (e) {
        debugPrint('Could not remove media item ${r.mediaId}: $e');
      }
    }
  }
}
