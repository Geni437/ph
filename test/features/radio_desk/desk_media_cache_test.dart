import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';
import 'package:kingdom_platform/features/radio_desk/data/desk_media_cache.dart';

void main() {
  late HttpServer server;
  late Directory dir;
  final List<String> requested = [];

  setUp(() async {
    requested.clear();
    dir = await Directory.systemTemp.createTemp('desk-cache-test');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) async {
        requested.add(request.uri.path);
        if (request.uri.path == '/files/missing.mp3') {
          request.response.statusCode = 404;
        } else if (request.uri.path == '/files/stalled.mp3') {
          // Starts the reply, then never sends more.
          request.response
            ..contentLength = 1000
            ..add(List<int>.filled(10, 7));
          await request.response.flush();
          return;
        } else {
          request.response.add(List<int>.filled(1000, 7));
        }
        await request.response.close();
      });
  });

  tearDown(() async {
    await server.close(force: true);
    await dir.delete(recursive: true);
  });

  DeskMediaCache cache() => DeskMediaCache(dio: Dio(), baseUrl: 'http://127.0.0.1:${server.port}', dir: dir);

  MediaServerItem item(String filePath) =>
      MediaServerItem(id: 'abc', title: 'Way Maker', contentType: 'radio_track', status: 'ready', filePath: filePath);

  test('downloads a file once and reuses it', () async {
    final String path = await cache().pathFor(item('files/abc.mp3'));
    expect(File(path).lengthSync(), 1000);
    expect(path, endsWith('abc.mp3'));
    expect(await cache().pathFor(item('files/abc.mp3')), path);
    expect(requested, ['/files/abc.mp3']);
  });

  test('a replaced file is fetched again', () async {
    await cache().pathFor(item('files/abc.mp3'));
    await cache().pathFor(item('files/abc-2.mp3'));
    expect(requested, ['/files/abc.mp3', '/files/abc-2.mp3']);
  });

  test('two plays of the same file share one download', () async {
    final DeskMediaCache c = cache();
    await Future.wait([c.pathFor(item('files/abc.mp3')), c.pathFor(item('files/abc.mp3'))]);
    expect(requested, ['/files/abc.mp3']);
  });

  test('a failed download leaves nothing behind', () async {
    await expectLater(cache().pathFor(item('files/missing.mp3')), throwsA(anything));
    expect(dir.listSync(), isEmpty);
  });

  test('a stalled download gives up, and a later try starts afresh', () async {
    final DeskMediaCache c = DeskMediaCache(
      dio: Dio(),
      baseUrl: 'http://127.0.0.1:${server.port}',
      dir: dir,
      stallTimeout: const Duration(milliseconds: 300),
    );
    await expectLater(
      c.pathFor(item('files/stalled.mp3')).timeout(const Duration(seconds: 5)),
      throwsA(isA<DioException>()),
    );
    expect(dir.listSync(), isEmpty);
    await expectLater(
      c.pathFor(item('files/stalled.mp3')).timeout(const Duration(seconds: 5)),
      throwsA(isA<DioException>()),
    );
    expect(requested, ['/files/stalled.mp3', '/files/stalled.mp3']);
  });

  test("an item that isn't uploaded yet can't be played", () async {
    await expectLater(
      cache().pathFor(const MediaServerItem(id: 'x', title: 'Soon', contentType: 'radio_track', status: 'uploading')),
      throwsA(isA<StateError>()),
    );
  });
}
