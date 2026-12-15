import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_server_remote_datasource.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';

/// Answers every request with [reply] and keeps what was asked.
class _Recorder implements HttpClientAdapter {
  _Recorder(this.reply);

  final Object? reply;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(reply),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

MediaServerRemoteDataSource _datasource(_Recorder server) => MediaServerRemoteDataSource(Dio()..httpClientAdapter = server);

void main() {
  test('a section reads its name, order and how many videos it holds', () {
    final TvSection s = TvSection.fromJson({'id': 's1', 'name': 'Sermons', 'sort_order': 1, 'item_count': 4});
    expect((s.id, s.name, s.sortOrder, s.itemCount), ('s1', 'Sermons', 1, 4));
  });

  test('a plan block reads its times in local time', () {
    final PlaylistBlock b = PlaylistBlock.fromJson({
      'mediaItemId': 'm1',
      'title': 'Healed',
      'sectionId': 's1',
      'sectionName': 'Testimonies',
      'startsAt': '2026-12-15T12:03:10.000Z',
      'endsAt': '2026-12-15T12:05:00.000Z',
    });
    expect(b.startsAt, DateTime.utc(2026, 12, 15, 12, 3, 10).toLocal());
    expect(b.startsAt.isUtc, isFalse);
    expect(b.endsAt.difference(b.startsAt), const Duration(seconds: 110));
    expect(b.sectionName, 'Testimonies');
  });

  test('a media item reads its section', () {
    final Map<String, dynamic> json = {'id': 'm', 'title': 't', 'content_type': 'tv_filler', 'status': 'ready'};
    expect(MediaServerItem.fromJson({...json, 'section_id': 's1'}).sectionId, 's1');
    expect(MediaServerItem.fromJson(json).sectionId, isNull);
  });

  test('the compact plan becomes one block per airing', () async {
    final _Recorder server = _Recorder({
      'items': [
        {'mediaItemId': 'm1', 'title': 'Healed', 'sectionId': 's1', 'sectionName': 'Testimonies'},
      ],
      'blocks': [
        [0, DateTime.utc(2026, 12, 15, 12).millisecondsSinceEpoch, DateTime.utc(2026, 12, 15, 12, 2).millisecondsSinceEpoch],
        [0, DateTime.utc(2026, 12, 15, 12, 2).millisecondsSinceEpoch, DateTime.utc(2026, 12, 15, 12, 4).millisecondsSinceEpoch],
      ],
    });
    final List<PlaylistBlock> plan = await _datasource(server).fetchTvPlan(DateTime(2026, 12, 15));
    expect(plan, hasLength(2));
    expect(plan.last.title, 'Healed');
    expect(plan.last.sectionName, 'Testimonies');
    expect(plan.last.startsAt, DateTime.utc(2026, 12, 15, 12, 2).toLocal());
    expect(plan.last.startsAt.isUtc, isFalse);
  });

  test('the plan is asked for one local day', () async {
    final _Recorder server = _Recorder({'items': <Object>[], 'blocks': <Object>[]});
    await _datasource(server).fetchTvPlan(DateTime(2026, 12, 15, 18, 30));
    expect(server.requests.single.uri.path, endsWith('/api/tv/plan'));
    expect(server.requests.single.uri.queryParameters['day'], '2026-12-15');
  });

  test('a TV video is in the loop unless it is set to a fixed time', () {
    final Map<String, dynamic> json = {'id': 'm', 'title': 't', 'content_type': 'other', 'status': 'ready'};
    final MediaServerItem loop = MediaServerItem.fromJson(json);
    final MediaServerItem fixed = MediaServerItem.fromJson({...json, 'tv_fixed': true});
    expect((loop.tvFixed, loop.isTvVideo, loop.inTvLoop), (false, true, true));
    expect((fixed.tvFixed, fixed.inTvLoop), (true, false));
    expect(MediaServerItem.fromJson({...json, 'content_type': 'tv_filler'}).inTvLoop, isTrue);
    expect(MediaServerItem.fromJson({...json, 'content_type': 'sermon'}).inTvLoop, isFalse);
    expect(MediaServerItem.fromJson({...json, 'content_type': 'radio_track'}).isTvVideo, isFalse);
  });

  test('a video is set to a fixed time', () async {
    final _Recorder server = _Recorder(null);
    await _datasource(server).updateMediaItem('m1', tvFixed: true);
    expect(server.requests.single.data, {'tvFixed': true});
  });

  test('a video is moved to a section', () async {
    final _Recorder server = _Recorder(null);
    await _datasource(server).updateMediaItem('m1', sectionId: 's2');
    expect(server.requests.single.method, 'PATCH');
    expect(server.requests.single.data, {'sectionId': 's2'});
  });

  test('a new item is created in a section', () async {
    final _Recorder server = _Recorder({'id': 'new'});
    await _datasource(server).createMediaItem(title: 'Sermon', sectionId: 's1');
    expect((server.requests.single.data as Map)['sectionId'], 's1');
  });
}
