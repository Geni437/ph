import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_server_remote_datasource.dart';
import 'package:kingdom_platform/features/live_church/data/media_compressor.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int _mb = 1024 * 1024;

/// A media server speaking enough of the API and tus for the upload client.
class _FakeServer implements HttpClientAdapter {
  final Map<String, Map<String, dynamic>> items = {};
  final Map<String, ({String itemId, int length})> uploadsByUrl = {};
  final Map<String, int> offsets = {};
  final List<String> log = [];
  final List<RequestOptions> requests = [];
  int _n = 0;

  /// PATCHes still to fail before reaching the server (a dropped connection).
  int failPatches = 0;

  /// Drops one PATCH after letting this many through.
  int? dropAfter;

  /// The next PATCH that completes the upload reaches the server, but its reply is lost.
  bool loseFinalReply = false;

  /// While set, each PATCH waits for it before being answered.
  Completer<void>? gate;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final String path = options.uri.path;
    final String method = options.method;
    if (method == 'POST' && path == '/api/media') {
      final String id = 'item-${++_n}';
      items[id] = {
        'id': id,
        'title': (options.data as Map)['title'],
        'content_type': 'radio_track',
        'status': 'processing',
        'file_path': null,
      };
      log.add('create $id');
      return _json(items[id]!, 201);
    }
    if (method == 'POST' && path == '/uploads') {
      final String meta = options.headers['Upload-Metadata'] as String;
      final String itemId = utf8.decode(base64.decode(meta.split(',').first.split(' ').last));
      final String url = '/uploads/up-${++_n}';
      uploadsByUrl[url] = (itemId: itemId, length: int.parse(options.headers['Upload-Length'] as String));
      offsets[url] = 0;
      return ResponseBody.fromString(
        '',
        201,
        headers: {
          'location': [url],
        },
      );
    }
    if (path.startsWith('/uploads/')) {
      final upload = uploadsByUrl[path];
      final bool gone = upload == null || !items.containsKey(upload.itemId);
      if (method == 'HEAD') {
        if (gone) return ResponseBody.fromString('', 404);
        if (items[upload.itemId]!['status'] == 'ready' && offsets[path] == upload.length) {
          return ResponseBody.fromString('', 410); // the finished file was moved away
        }
        return ResponseBody.fromString(
          '',
          200,
          headers: {
            'upload-offset': ['${offsets[path]}'],
          },
        );
      }
      // PATCH
      final int length = (await requestStream!.fold<int>(0, (n, c) => n + c.length));
      if (gate != null) await gate!.future;
      final bool drop = dropAfter == 0;
      if (dropAfter != null) dropAfter = drop ? null : dropAfter! - 1;
      if (failPatches > 0 || drop) {
        if (!drop) failPatches--;
        log.add('drop ${upload?.itemId} $length');
        throw const SocketException('connection reset');
      }
      if (upload == null || !items.containsKey(upload.itemId)) return ResponseBody.fromString('', 404);
      final int offset = int.parse(options.headers['Upload-Offset'] as String);
      if (offset != offsets[path]) return ResponseBody.fromString('', 409);
      offsets[path] = offset + length;
      log.add('patch ${upload.itemId} $length');
      if (offsets[path] == upload.length) {
        items[upload.itemId]!
          ..['status'] = 'ready'
          ..['file_path'] = 'files/${upload.itemId}-${_n++}.mp3';
        if (loseFinalReply) {
          loseFinalReply = false;
          throw DioException.receiveTimeout(timeout: const Duration(minutes: 2), requestOptions: options);
        }
      }
      return ResponseBody.fromString(
        '',
        204,
        headers: {
          'upload-offset': ['${offsets[path]}'],
        },
      );
    }
    final RegExpMatch? item = RegExp(r'^/api/media/([\w-]+)$').firstMatch(path);
    if (item != null) {
      final String id = item.group(1)!;
      if (method == 'DELETE') {
        log.add('delete $id');
        items.remove(id);
        return ResponseBody.fromString('', 204);
      }
      if (!items.containsKey(id)) return _json({'error': 'not found'}, 404);
      return _json(items[id]!, 200);
    }
    return ResponseBody.fromString('', 404);
  }

  ResponseBody _json(Map<String, dynamic> body, int status) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  List<int> patchSizes(String itemId) => [
    for (final l in log)
      if (l.startsWith('patch $itemId ')) int.parse(l.split(' ').last),
  ];

  @override
  void close({bool force = false}) {}
}

/// Stands in for GStreamer: "compresses" to a file of [shrinkTo] bytes, or
/// leaves the file alone when that is null.
class _FakeCompressor implements MediaCompressor {
  _FakeCompressor(this.dir);

  final Directory dir;
  final List<String> offered = [];
  int? shrinkTo;
  bool fail = false;
  Completer<void>? gate;
  bool sawCancel = false;
  Set<String>? kept;

  @override
  Future<XFile?> compress(
    XFile file, {
    required String name,
    required void Function(double progress) onProgress,
    required Future<void> cancelled,
  }) async {
    offered.add(file.name);
    unawaited(cancelled.then((_) => sawCancel = true));
    onProgress(0.5);
    if (gate != null) await Future.any([gate!.future, cancelled]);
    if (sawCancel) return null;
    if (fail) throw const ProcessException('gst-launch-1.0', [], 'no encoder');
    if (shrinkTo == null) return null;
    final File out = File('${dir.path}/compressed-$name.mp4')..writeAsBytesSync(Uint8List(shrinkTo!));
    return XFile(out.path);
  }

  @override
  Future<void> removeLeftovers(Set<String> keep) async => kept = keep;
}

void main() {
  late Directory dir;
  late _FakeServer server;
  late _FakeCompressor compressor;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('upload-test-');
    server = _FakeServer();
    compressor = _FakeCompressor(dir);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  XFile file(String name, int bytes) {
    final File f = File('${dir.path}${Platform.pathSeparator}$name')..writeAsBytesSync(Uint8List(bytes));
    return XFile(f.path, name: name);
  }

  MediaServerRemoteDataSource client() => MediaServerRemoteDataSource(
    Dio()..httpClientAdapter = server,
    retryDelay: (_) => Duration.zero,
    compressor: compressor,
  );

  int uploadedLength(String itemId) => server.uploadsByUrl.values.lastWhere((u) => u.itemId == itemId).length;

  test('two uploads started together are sent one after the other', () async {
    final ds = client();
    final a = ds.uploadMedia(file: file('a.mp3', 6 * _mb), title: 'A');
    final b = ds.uploadMedia(file: file('b.mp3', 6 * _mb), title: 'B');
    await Future.wait([a, b]);
    final List<String> patches = server.log.where((l) => l.startsWith('patch')).map((l) => l.split(' ')[1]).toList();
    // Every chunk of the first upload before any chunk of the second.
    final int lastOfFirst = patches.lastIndexOf(patches.first);
    expect(patches.skip(lastOfFirst + 1).contains(patches.first), isFalse);
    expect(patches.take(lastOfFirst + 1).every((p) => p == patches.first), isTrue);
    expect(patches.toSet().length, 2);
  });

  test('the one waiting its turn is listed as waiting, then sending', () async {
    final ds = client();
    server.gate = Completer<void>();
    final a = ds.uploadMedia(file: file('a.mp3', 3 * _mb), title: 'A');
    final b = ds.uploadMedia(file: file('b.mp3', 3 * _mb), title: 'B');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final phases = {for (final u in ds.uploads.value.values) u.title: u.phase};
    expect(phases, {'A': MediaUploadPhase.sending, 'B': MediaUploadPhase.waiting});
    server.gate!.complete();
    server.gate = null;
    await Future.wait([a, b]);
    expect(ds.uploads.value, isEmpty);
  });

  test('a slow server gets two minutes to acknowledge each chunk', () async {
    await client().uploadMedia(file: file('a.mp3', 3 * _mb), title: 'A');
    for (final r in server.requests.where((r) => r.uri.path.startsWith('/uploads'))) {
      expect(r.receiveTimeout, greaterThanOrEqualTo(const Duration(minutes: 1)), reason: r.method);
      if (r.method == 'PATCH') expect(r.receiveTimeout, greaterThanOrEqualTo(const Duration(minutes: 2)));
    }
  });

  test('chunks grow on a good connection, up to 16 MB, and shrink after a failure', () async {
    final ds = client();
    await ds.uploadMedia(file: file('big.mp3', 60 * _mb), title: 'Big');
    final List<int> sizes = server.patchSizes('item-1');
    expect(sizes.first, 2 * _mb);
    expect(sizes.reduce((a, b) => a > b ? a : b), 16 * _mb);

    server.log.clear();
    server.dropAfter = 2; // chunks are at 16 MB by now
    final String id = (await ds.uploadMedia(file: file('big2.mp3', 60 * _mb), title: 'Big 2')).mediaItemId;
    final List<int> after = server.patchSizes(id);
    final int dropAt = server.log.indexWhere((l) => l.startsWith('drop'));
    final int before = server.log
        .take(dropAt)
        .where((l) => l.startsWith('patch'))
        .map((l) => int.parse(l.split(' ').last))
        .last;
    final int firstAfter = int.parse(server.log.skip(dropAt).firstWhere((l) => l.startsWith('patch')).split(' ').last);
    expect(firstAfter, lessThan(before));
    expect(after, isNotEmpty);
  });

  test('a connection that keeps failing pauses the upload; Resume finishes it', () async {
    final ds = client();
    server.failPatches = 1000;
    Object? error;
    try {
      await ds.uploadMedia(file: file('a.mp3', 5 * _mb), title: 'A');
    } on Object catch (e) {
      error = e;
    }
    expect(error, isA<MediaUploadPaused>());
    final String id = (error! as MediaUploadPaused).mediaItemId;
    expect(ds.uploads.value[id]?.phase, MediaUploadPhase.paused);

    server.failPatches = 0;
    final result = await ds.resumeUpload(id);
    expect(result.mediaItemId, id);
    expect(server.items[id]!['status'], 'ready');
    expect(ds.uploads.value, isEmpty);
    // One item, not a new one per attempt.
    expect(server.log.where((l) => l.startsWith('create')), hasLength(1));
  });

  test('a paused upload can be resumed after the app restarts', () async {
    server.failPatches = 1000;
    final XFile f = file('a.mp3', 5 * _mb);
    await expectLater(client().uploadMedia(file: f, title: 'A'), throwsA(isA<MediaUploadPaused>()));

    final ds = client(); // the app restarted
    await ds.restorePausedUploads();
    final MediaUpload paused = ds.uploads.value.values.single;
    expect((paused.title, paused.phase), ('A', MediaUploadPhase.paused));
    server.failPatches = 0;
    await ds.resumeUpload(paused.mediaItemId);
    expect(server.items[paused.mediaItemId]!['status'], 'ready');

    final again = client();
    await again.restorePausedUploads();
    expect(again.uploads.value, isEmpty);
  });

  test('deleting an item stops its upload', () async {
    final ds = client();
    server.gate = Completer<void>();
    final Future<Object?> upload = ds
        .uploadMedia(file: file('a.mp3', 20 * _mb), title: 'A')
        .then<Object?>((_) => null, onError: (Object e) => e);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final String id = ds.uploads.value.keys.single;
    await ds.deleteMediaItem(id);
    server.gate!.complete();
    server.gate = null;
    expect(await upload, isA<MediaUploadCancelled>());
    final int deletedAt = server.log.indexOf('delete $id');
    expect(server.log.skip(deletedAt + 1).where((l) => l.startsWith('patch')), isEmpty);
    expect(ds.uploads.value, isEmpty);
  });

  test('deleting a paused upload forgets it, also after a restart', () async {
    server.failPatches = 1000;
    final ds = client();
    final Object error = await ds
        .uploadMedia(file: file('a.mp3', 3 * _mb), title: 'A')
        .then<Object>((_) => 'done', onError: (Object e) => e);
    final String id = (error as MediaUploadPaused).mediaItemId;
    await ds.deleteMediaItem(id);
    expect(ds.uploads.value, isEmpty);
    final again = client();
    await again.restorePausedUploads();
    expect(again.uploads.value, isEmpty);
  });

  test('an upload whose last reply was lost still counts as finished', () async {
    server.loseFinalReply = true;
    final result = await client().uploadMedia(file: file('a.mp3', 3 * _mb), title: 'A');
    expect(result.url, endsWith(server.items[result.mediaItemId]!['file_path'] as String));
  });

  group('compressing video first', () {
    test('a video is compressed, the smaller copy uploaded, then removed', () async {
      compressor
        ..shrinkTo = 1 * _mb
        ..gate = Completer<void>();
      final ds = client();
      final upload = ds.uploadMedia(file: file('talk.mp4', 6 * _mb), title: 'Talk', contentType: 'other');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final MediaUpload row = ds.uploads.value.values.single;
      expect((row.phase, row.progress), (MediaUploadPhase.compressing, 0.5));
      compressor.gate!.complete();
      final result = await upload;
      expect(compressor.offered, ['talk.mp4']);
      expect(uploadedLength(result.mediaItemId), 1 * _mb);
      expect(File('${dir.path}/compressed-${result.mediaItemId}.mp4').existsSync(), isFalse);
    });

    test('radio tracks and jingles are never offered', () async {
      compressor.shrinkTo = 1 * _mb;
      final ds = client();
      await ds.uploadMedia(file: file('song.mp3', 3 * _mb), title: 'Song', contentType: 'radio_track');
      await ds.uploadMedia(file: file('id.mp3', 3 * _mb), title: 'ID', contentType: 'jingle');
      expect(compressor.offered, isEmpty);
    });

    test('when compression fails the original is uploaded', () async {
      compressor.fail = true;
      final result = await client().uploadMedia(file: file('talk.mp4', 3 * _mb), title: 'Talk', contentType: 'other');
      expect(uploadedLength(result.mediaItemId), 3 * _mb);
    });

    test('deleting the item while it is compressing stops it', () async {
      compressor
        ..shrinkTo = 1 * _mb
        ..gate = Completer<void>();
      final ds = client();
      final Future<Object?> upload = ds
          .uploadMedia(file: file('talk.mp4', 6 * _mb), title: 'Talk', contentType: 'other')
          .then<Object?>((_) => null, onError: (Object e) => e);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await ds.deleteMediaItem(ds.uploads.value.keys.single);
      expect(await upload, isA<MediaUploadCancelled>());
      expect(compressor.sawCancel, isTrue);
      expect(server.uploadsByUrl, isEmpty);
      expect(ds.uploads.value, isEmpty);
    });

    test('a paused compressed upload resumes after a restart without compressing again', () async {
      compressor.shrinkTo = 2 * _mb;
      server.failPatches = 1000;
      final XFile original = file('talk.mp4', 6 * _mb);
      await expectLater(
        client().uploadMedia(file: original, title: 'Talk', contentType: 'other'),
        throwsA(isA<MediaUploadPaused>()),
      );
      server.failPatches = 0;
      final ds = client(); // the app restarted
      await ds.restorePausedUploads();
      expect(compressor.kept, hasLength(1)); // the compressed copy is kept for it
      final result = await ds.uploadMedia(file: original, title: 'Talk', contentType: 'other');
      expect(compressor.offered, ['talk.mp4']);
      expect(server.log.where((l) => l.startsWith('create')), hasLength(1));
      expect(uploadedLength(result.mediaItemId), 2 * _mb);
    });
  });
}
