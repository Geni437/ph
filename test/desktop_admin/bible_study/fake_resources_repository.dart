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
  Future<void> create({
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
    items.add(BibleStudyResource(
      id: 'n${items.length}', courseId: courseId, lessonId: lessonId, kind: kind,
      title: title, url: url, sortOrder: sortOrder,
    ));
  }

  @override
  Future<void> delete(BibleStudyResource r) async {
    calls.add('delete:${r.id}');
    items.removeWhere((i) => i.id == r.id);
  }

  @override
  Future<void> reorder(List<String> idsInOrder) async => calls.add('reorder:${idsInOrder.join(',')}');

  @override
  Future<void> removeFilesForCourse(String courseId) async => calls.add('files:course:$courseId');

  @override
  Future<void> removeFilesForLesson(String lessonId) async => calls.add('files:lesson:$lessonId');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
