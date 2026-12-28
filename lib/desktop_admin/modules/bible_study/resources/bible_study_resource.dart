/// What a course resource is. Shared with the Prayer Watch app's Academy
/// through the `bible_study_resources` table (migration 00095).
enum ResourceKind { pdf, audio, video, link }

/// A file or link attached to a whole course ([lessonId] null) or to one day.
class BibleStudyResource {
  const BibleStudyResource({
    required this.id,
    required this.courseId,
    required this.kind,
    required this.title,
    required this.url,
    required this.sortOrder,
    this.lessonId,
    this.mediaId,
    this.storagePath,
  });

  factory BibleStudyResource.fromRow(Map<String, dynamic> r) {
    final String kindName = r['kind'] as String;
    final ResourceKind kind = ResourceKind.values.firstWhere(
      (k) => k.name == kindName,
      orElse: () => throw FormatException('Unknown resource kind: $kindName'),
    );
    return BibleStudyResource(
      id: r['id'] as String,
      courseId: r['course_id'] as String,
      lessonId: r['lesson_id'] as String?,
      kind: kind,
      title: r['title'] as String,
      url: r['url'] as String,
      mediaId: r['media_id'] as String?,
      storagePath: r['storage_path'] as String?,
      sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String courseId;
  final String? lessonId;
  final ResourceKind kind;
  final String title;

  /// PDF: the public bucket URL. Audio/video: the media server file URL
  /// (played through resolvePlayback). Link: the https address.
  final String url;
  final String? mediaId;
  final String? storagePath;
  final int sortOrder;
}
