import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/bible_study_resource.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_repository.dart';

/// In-memory stand-in for the admin's course resources.
class FakeResourcesRepository implements ResourcesRepository {
  final List<BibleStudyResource> items = [];
  final List<String> calls = [];

  @override
  Future<List<BibleStudyResource>> list(String courseId) async =>
      (items.where((r) => r.courseId == courseId).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)));

  @override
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
    calls.add('create:${kind.name}:$title:$url:${lessonId ?? 'course'}');
    if (failCreate) throw Exception('insert refused');
    final BibleStudyResource r = BibleStudyResource(
      id: 'n${items.length}', courseId: courseId, lessonId: lessonId, kind: kind,
      title: title, url: url, mediaId: mediaId, sortOrder: sortOrder,
    );
    items.add(r);
    return r;
  }

  bool failCreate = false;

  @override
  Future<void> delete(BibleStudyResource r) async {
    calls.add('delete:${r.id}');
    items.removeWhere((i) => i.id == r.id);
  }

  @override
  Future<void> reorder(List<String> idsInOrder) async => calls.add('reorder:${idsInOrder.join(',')}');

  @override
  Future<List<BibleStudyResource>> forCourse(String courseId) async {
    calls.add('read:course:$courseId');
    return items.where((r) => r.courseId == courseId).toList();
  }

  @override
  Future<List<BibleStudyResource>> forLesson(String lessonId) async {
    calls.add('read:lesson:$lessonId');
    return items.where((r) => r.lessonId == lessonId).toList();
  }

  @override
  Future<void> removeFiles(List<BibleStudyResource> rows) async =>
      calls.add('files:${rows.map((r) => r.id).join(',')}');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
