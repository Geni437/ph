import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/live_tv_segment.dart';
import 'package:kingdom_platform/features/church_hub/domain/repositories/live_tv_segment_repository.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_server_remote_datasource.dart';

/// A real WebSocket server speaking the engine side of mixer/PROTOCOL.md §2.
class FakeMixerEngine {
  FakeMixerEngine._(this._server);

  final HttpServer _server;
  WebSocket? _socket;
  final List<Map<String, dynamic>> commands = [];
  String? lastKey;

  static Future<FakeMixerEngine> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final engine = FakeMixerEngine._(server);
    server.listen((request) async {
      engine.lastKey = request.uri.queryParameters['key'];
      final socket = await WebSocketTransformer.upgrade(request);
      engine._socket = socket;
      socket.listen((message) {
        if (message is String) {
          final command = (jsonDecode(message) as Map).cast<String, dynamic>();
          engine.commands.add(command);
        }
      });
    });
    return engine;
  }

  Uri get controlUri => Uri.parse('ws://127.0.0.1:${_server.port}/control?key=test-key');

  bool get hasClient => _socket != null;

  void sendJson(Map<String, dynamic> message) => _socket!.add(jsonEncode(message));

  void sendBytes(List<int> bytes) => _socket!.add(bytes);

  /// Completes with the [n]th (1-based) command of [type], counting ones
  /// already received, so a command sent before the call isn't missed.
  Future<Map<String, dynamic>> nthCommand(String type, [int n = 1]) async {
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (DateTime.now().isBefore(deadline)) {
      final matching = ofType(type).toList();
      if (matching.length >= n) return matching[n - 1];
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    throw StateError('no command #$n of type $type; got ${commands.map((c) => c['type']).toList()}');
  }

  Iterable<Map<String, dynamic>> ofType(String type) => commands.where((c) => c['type'] == type);

  Future<void> close() async {
    await _socket?.close();
    await _server.close(force: true);
  }
}

Map<String, dynamic> stateMessage({
  List<Map<String, dynamic>> cameras = const [],
  String? program,
  String? preview,
  String live = 'off',
}) {
  return {
    'type': 'state',
    'cameras': cameras,
    'program': program,
    'preview': preview,
    'fadeToBlack': false,
    'lowerThird': {'visible': false, 'title': '', 'subtitle': ''},
    'audio': {'source': 'program', 'gainDb': 0},
    'output': {'width': 640, 'height': 360, 'videoKbps': 400, 'audioKbps': 64, 'fps': 30},
    'live': {'state': live, 'sinceMs': 0, 'kbps': 0, 'droppedFrames': 0},
    'engine': {'cpuPct': 12, 'encoder': 'x264'},
  };
}

Map<String, dynamic> camera(String id, String name) => {
      'deviceId': id,
      'name': name,
      'connected': true,
      'tier': 'low',
      'batteryPct': 80,
      'tempC': 33.0,
      'kbps': 500,
      'audioLevelDb': -20.0,
    };

/// Hands out numbered signed URLs, or fails with [failWithStatus].
class FakeMediaServer extends MediaServerRemoteDataSource {
  FakeMediaServer() : super(Dio());

  int publishUrlCalls = 0;
  int? failWithStatus;

  /// Set to offer the WebSocket route; [rtmpBase] decides whether RTMP is reachable.
  String? wsUrl;
  String rtmpBase = 'rtmp://relay';

  @override
  Future<({String rtmpUrl, String? wsUrl, String hlsUrl})> requestLivePublishUrl({String streamKey = 'main'}) async {
    publishUrlCalls++;
    final int? status = failWithStatus;
    if (status != null) {
      final options = RequestOptions(path: '/api/live/publish-url');
      throw DioException(
        requestOptions: options,
        response: Response<void>(requestOptions: options, statusCode: status),
        type: DioExceptionType.badResponse,
      );
    }
    return (
      rtmpUrl: '$rtmpBase/live/main?sign=$publishUrlCalls',
      wsUrl: wsUrl == null ? null : '$wsUrl?sign=$publishUrlCalls',
      hlsUrl: 'https://media-live.example/hls/live/main/index.m3u8',
    );
  }
}

class FakeSegmentRepository implements LiveTvSegmentRepository {
  final List<LiveTvSegment> segments = [];
  int _next = 1;

  @override
  Future<Result<void>> createAndGoLive({
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
    String? streamUrl,
  }) async {
    for (var i = 0; i < segments.length; i++) {
      segments[i] = segments[i].copyWith(isLive: false);
    }
    segments.add(LiveTvSegment(id: '${_next++}', isLive: true, title: title, streamUrl: streamUrl));
    return const Result.success(null);
  }

  @override
  Future<Result<void>> archiveSegment(String segmentId) async {
    final i = segments.indexWhere((s) => s.id == segmentId);
    if (i >= 0) segments[i] = segments[i].copyWith(isLive: false);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteSegment(String segmentId) async => const Result.success(null);

  @override
  Future<Result<List<LiveTvSegment>>> getSegments() async => Result.success(List.of(segments));
}
