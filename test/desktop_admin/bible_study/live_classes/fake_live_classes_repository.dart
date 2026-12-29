import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_class.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_classes_repository.dart';

/// In-memory stand-in for a course's live classes.
class FakeLiveClassesRepository implements LiveClassesRepository {
  final List<AdminLiveClass> items = [];
  final List<String> calls = [];

  @override
  String? get accessToken => 'tok';

  @override
  Future<List<AdminLiveClass>> list(String courseId) async => items.where((c) => c.courseId == courseId).toList();

  @override
  Future<AdminLiveClass> create({
    required String courseId,
    required String lessonId,
    required String title,
    required DateTime startsAt,
    required int minutes,
  }) async {
    calls.add('create:$lessonId:${title.trim()}:$minutes');
    final AdminLiveClass c = AdminLiveClass(
      id: 'n${items.length}', courseId: courseId, lessonId: lessonId, title: title.trim(),
      startsAt: startsAt, minutes: minutes, status: AdminClassStatus.scheduled,
    );
    items.add(c);
    return c;
  }

  @override
  Future<void> update(String id, {required String lessonId, required String title, required DateTime startsAt, required int minutes}) async {
    calls.add('update:$id:$lessonId:$title:$minutes');
  }

  @override
  Future<void> markStatus(String id, AdminClassStatus status) async => calls.add('status:$id:${status.name}');

  @override
  Future<void> cancel(String id) async => calls.add('cancel:$id');
}
