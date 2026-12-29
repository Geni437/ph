import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_class.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_classes_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> row(String id, {String status = 'scheduled'}) => {
      'id': id,
      'course_id': 'c1',
      'lesson_id': 'l1',
      'title': 'Prayer basics',
      'starts_at': '2026-12-30T17:00:00Z',
      'minutes': 60,
      'teacher_id': null,
      'status': status,
    };

void main() {
  final List<http.Request> seen = [];
  late LiveClassesRepository repo;

  setUp(() {
    seen.clear();
    final MockClient client = MockClient((req) async {
      seen.add(req);
      final Object body = req.method == 'GET' ? [row('a')] : (req.method == 'POST' ? row('n') : []);
      return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'}, request: req);
    });
    repo = LiveClassesRepository(SupabaseClient('http://supabase.test', 'anon', httpClient: client));
  });

  test('a row parses, with its stream key and end time', () {
    final AdminLiveClass c = AdminLiveClass.fromRow(row('0123456789abcdef-0000'));
    expect(c.status, AdminClassStatus.scheduled);
    expect(c.startsAt, DateTime.utc(2026, 12, 30, 17));
    expect(c.endsAt, DateTime.utc(2026, 12, 30, 18));
    expect(c.streamKey, 'class-0123456789ab');
    expect(AdminLiveClass.fromRow(row('x', status: 'live')).status, AdminClassStatus.live);
    expect(() => AdminLiveClass.fromRow(row('x', status: 'odd')), throwsFormatException);
  });

  test("a course's classes are listed soonest first", () async {
    final list = await repo.list('c1');
    expect(list.single.id, 'a');
    final Uri u = seen.single.url;
    expect(u.queryParameters['course_id'], 'eq.c1');
    expect(u.queryParameters['order'], startsWith('starts_at.asc'));
  });

  test('scheduling sends the day, title, time in UTC and length', () async {
    await repo.create(courseId: 'c1', lessonId: 'l1', title: '  Prayer basics ', startsAt: DateTime.utc(2026, 12, 30, 17), minutes: 45);
    final http.Request r = seen.single;
    expect(r.method, 'POST');
    final Map<String, dynamic> body = jsonDecode(r.body) as Map<String, dynamic>;
    expect(body['title'], 'Prayer basics');
    expect(body['lesson_id'], 'l1');
    expect(body['starts_at'], '2026-12-30T17:00:00.000Z');
    expect(body['minutes'], 45);
    expect(body['status'], 'scheduled');
  });

  test('editing and cancelling patch the one class', () async {
    await repo.update('a', lessonId: 'l2', title: 'New', startsAt: DateTime.utc(2026, 12, 31, 9), minutes: 30);
    await repo.cancel('a');
    expect(seen.every((r) => r.method == 'PATCH' && r.url.queryParameters['id'] == 'eq.a'), isTrue);
    expect(jsonDecode(seen.last.body), {'status': 'cancelled'});
  });

  test('marking live and ended stamps the times', () async {
    await repo.markStatus('a', AdminClassStatus.live);
    await repo.markStatus('a', AdminClassStatus.ended);
    final live = jsonDecode(seen[0].body) as Map<String, dynamic>;
    final ended = jsonDecode(seen[1].body) as Map<String, dynamic>;
    expect(live['status'], 'live');
    expect(live.containsKey('started_at') && live['ended_at'] == null, isTrue);
    expect(ended['status'], 'ended');
    expect(ended['ended_at'], isNotNull);
    expect(seen.every((r) => r.method == 'PATCH' && r.url.queryParameters['id'] == 'eq.a'), isTrue);
  });
}
