import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kingdom_platform/desktop_admin/modules/prayer_watch/prayer_watch_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// supabase-dart's order() is descending unless told otherwise.
void main() {
  final List<Uri> seen = [];
  late SupabasePrayerWatchRepository repo;

  setUp(() {
    seen.clear();
    final MockClient client = MockClient((req) async {
      seen.add(req.url);
      return http.Response(jsonEncode([]), 200, headers: {'content-type': 'application/json'}, request: req);
    });
    repo = SupabasePrayerWatchRepository(SupabaseClient('http://supabase.test', 'anon', httpClient: client));
  });

  test('a watch\'s hours are listed in time order', () async {
    await repo.slotsOf('w1');
    expect(seen.single.queryParameters['order'], startsWith('starts_at.asc'));
  });

  test('member search results are in alphabetical order', () async {
    await repo.searchMembers('nda');
    expect(seen.single.queryParameters['order'], startsWith('display_name.asc'));
  });
}
