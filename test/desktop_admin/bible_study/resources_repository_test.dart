import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/bible_study_resource.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> row(String id, String kind, {String? lesson, String? path, String? media, int order = 0}) => {
      'id': id,
      'course_id': 'c1',
      'lesson_id': lesson,
      'kind': kind,
      'title': 'T $id',
      'url': 'https://x.test/$id',
      'media_id': media,
      'storage_path': path,
      'sort_order': order,
    };

void main() {
  final List<http.Request> seen = [];
  final List<String> mediaDeleted = [];
  List<Map<String, dynamic>> rows = [];
  int storageStatus = 200;
  late ResourcesRepository repo;

  setUp(() {
    seen.clear();
    mediaDeleted.clear();
    rows = [];
    storageStatus = 200;
    final MockClient client = MockClient((req) async {
      seen.add(req);
      final bool storage = req.url.path.startsWith('/storage/');
      final int status = storage ? storageStatus : 200;
      final Object body = storage ? [] : (req.method == 'GET' ? rows : []);
      return http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'}, request: req);
    });
    repo = ResourcesRepository(
      SupabaseClient('http://supabase.test', 'anon', httpClient: client),
      deleteMedia: (id) async => mediaDeleted.add(id),
    );
  });

  test('a course\'s resources are listed in their set order', () async {
    await repo.list('c1');
    final Uri u = seen.single.url;
    expect(u.queryParameters['order'], startsWith('sort_order.asc'));
    expect(u.queryParameters['course_id'], 'eq.c1');
  });

  test('every kind parses, an unknown one is refused', () {
    for (final ResourceKind k in ResourceKind.values) {
      expect(BibleStudyResource.fromRow(row('r', k.name)).kind, k);
    }
    expect(BibleStudyResource.fromRow(row('r', 'pdf', lesson: 'l1')).lessonId, 'l1');
    expect(() => BibleStudyResource.fromRow(row('r', 'zip')), throwsFormatException);
  });

  test('deleting a PDF removes its stored file and its row', () async {
    await repo.delete(BibleStudyResource.fromRow(row('r1', 'pdf', path: 'c1/a.pdf')));
    expect(seen.any((r) => r.url.path.contains('/storage/v1/object/course-resources') && r.body.contains('c1/a.pdf')), isTrue);
    expect(seen.any((r) => r.method == 'DELETE' && r.url.path.endsWith('/bible_study_resources')), isTrue);
    expect(mediaDeleted, isEmpty);
  });

  test('deleting a video removes its media item and its row', () async {
    await repo.delete(BibleStudyResource.fromRow(row('r2', 'video', media: 'm1')));
    expect(mediaDeleted, ['m1']);
    expect(seen.any((r) => r.url.path.startsWith('/storage/')), isFalse);
    expect(seen.any((r) => r.method == 'DELETE' && r.url.path.endsWith('/bible_study_resources')), isTrue);
  });

  test('before a course is deleted, all its files are removed', () async {
    rows = [row('r1', 'pdf', path: 'c1/a.pdf'), row('r2', 'video', media: 'm1'), row('r3', 'link')];
    await repo.removeFilesForCourse('c1');
    expect(seen.first.url.queryParameters['course_id'], 'eq.c1');
    expect(seen.any((r) => r.url.path.startsWith('/storage/') && r.body.contains('c1/a.pdf')), isTrue);
    expect(mediaDeleted, ['m1']);
  });

  test('before a day is deleted, its files are removed', () async {
    rows = [row('r2', 'audio', lesson: 'l1', media: 'm2')];
    await repo.removeFilesForLesson('l1');
    expect(seen.first.url.queryParameters['lesson_id'], 'eq.l1');
    expect(mediaDeleted, ['m2']);
  });

  test('a file that will not delete does not stop the course delete', () async {
    rows = [row('r1', 'pdf', path: 'c1/a.pdf'), row('r2', 'video', media: 'm1')];
    storageStatus = 500;
    repo = ResourcesRepository(
      SupabaseClient('http://supabase.test', 'anon', httpClient: MockClient((req) async {
        final bool storage = req.url.path.startsWith('/storage/');
        return http.Response(jsonEncode(storage ? {'error': 'x'} : rows), storage ? 500 : 200,
            headers: {'content-type': 'application/json'}, request: req);
      })),
      deleteMedia: (id) async => throw Exception('media server down'),
    );
    await expectLater(repo.removeFilesForCourse('c1'), completes);
  });

  test('reorder writes each position', () async {
    await repo.reorder(['b', 'a']);
    final List<http.Request> patches = seen.where((r) => r.method == 'PATCH').toList();
    expect(patches.length, 2);
    expect(patches[0].url.queryParameters['id'], 'eq.b');
    expect(jsonDecode(patches[0].body), {'sort_order': 0});
    expect(jsonDecode(patches[1].body), {'sort_order': 1});
  });
}
