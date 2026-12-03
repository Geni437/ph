import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/media_server_remote_datasource.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/media_server_provider.dart';
import 'package:kingdom_platform/features/live_production/data/mixer_engine_launcher.dart';
import 'package:kingdom_platform/features/live_production/data/radio_mic_broadcaster.dart';
import 'package:kingdom_platform/features/live_production/presentation/providers/radio_mic_controller.dart';
import 'package:kingdom_platform/features/radio_desk/data/radio_desk_protocol.dart';
import 'package:kingdom_platform/features/radio_desk/presentation/providers/radio_desk_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `kingdom_mixer --mode radio` as far as the controller can tell: answers
/// every command, replies to the ones that have replies, records the rest.
class _FakeEngine {
  late final HttpServer _server;
  final List<Map<String, dynamic>> commands = [];
  WebSocket? _socket;
  final Completer<void> _connected = Completer();

  /// The controller's socket is open on this side too.
  Future<void> get connected => _connected.future;

  Uri get uri => Uri.parse('ws://127.0.0.1:${_server.port}/control?key=k');

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      final WebSocket socket = await WebSocketTransformer.upgrade(request);
      _socket = socket;
      if (!_connected.isCompleted) _connected.complete();
      send({'type': 'hello', 'engine': 'kingdom_mixer', 'mode': 'radio'});
      send(_state([]));
      socket.listen((data) {
        final Map<String, dynamic> cmd = (jsonDecode(data as String) as Map).cast<String, dynamic>();
        commands.add(cmd);
        final Object? id = cmd['id'];
        switch (cmd['type']) {
          case 'listInputs':
            send({
              'type': 'inputs',
              'id': id,
              'inputs': [
                {'id': 'umc', 'name': 'IN 1-4 (UMC404HD)', 'channels': 4, 'virtual': false},
              ],
            });
          case 'listOutputs':
            send({'type': 'outputs', 'id': id, 'outputs': <Object>[]});
          case 'addStrip':
            send({'type': 'stripAdded', 'id': id, 'stripId': 's1'});
        }
        send({'type': 'ack', 'id': id, 'ok': true, 'error': null});
      });
    });
  }

  void send(Map<String, dynamic> event) {
    final WebSocket? socket = _socket;
    // A test that ends quickly closes the socket under a late reply.
    if (socket == null || socket.closeCode != null) return;
    try {
      socket.add(jsonEncode(event));
    } on Object {
      // Closed in between.
    }
  }

  Iterable<Map<String, dynamic>> sent(String type) => commands.where((c) => c['type'] == type);

  Future<void> stop() async {
    await _socket?.close();
    await _server.close(force: true);
  }
}

Map<String, dynamic> _state(List<Map<String, dynamic>> strips, {String live = 'off'}) => {
  'type': 'state',
  'strips': strips,
  'master': {'db': 0},
  'effects': {'reverb': 0.5, 'echoMs': 300},
  'monitor': {'deviceId': null, 'status': 'off', 'error': null},
  'live': live,
  'liveError': null,
};

Map<String, dynamic> _strip(String id, String name) => {
  'id': id,
  'name': name,
  'source': {'kind': 'device', 'deviceId': 'umc', 'channels': 'stereo'},
  'settings': {'preset': 'studioMic'},
  'status': 'ok',
};

class _FakeMediaServer extends MediaServerRemoteDataSource {
  _FakeMediaServer() : super(Dio());

  final List<String> streamKeys = [];

  @override
  Future<({String rtmpUrl, String? wsUrl, String hlsUrl})> requestLivePublishUrl({String streamKey = 'main'}) async {
    streamKeys.add(streamKey);
    return (
      rtmpUrl: 'rtmp://media/live/$streamKey?sign=${streamKeys.length}',
      wsUrl: 'wss://media/api/live/ingest/$streamKey?sign=${streamKeys.length}',
      hlsUrl: 'https://media/hls/$streamKey/index.m3u8',
    );
  }
}

/// The plain microphone path, without spawning GStreamer's tools.
class _FakeMicBackend extends RadioMicBackend {
  final List<String> started = [];

  @override
  Future<List<RadioInput>> listInputs() async => const [RadioInput(name: 'Microphone (USB)', id: 'usb')];

  @override
  RadioMicBroadcaster create(void Function(String) onEnded) => _FakeBroadcaster(this, onEnded);
}

class _FakeBroadcaster extends RadioMicBroadcaster {
  _FakeBroadcaster(this.backend, void Function(String) onEnded) : super(onEnded: onEnded);
  final _FakeMicBackend backend;

  @override
  Future<void> start(RadioInput input, RadioPublishTarget target) async => backend.started.add(target.wsUrl ?? '');

  @override
  Future<void> stop() async {}
}

Future<void> _until(bool Function() test, {Duration timeout = const Duration(seconds: 5)}) async {
  final DateTime end = DateTime.now().add(timeout);
  while (!test()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late _FakeEngine engine;
  late _FakeMediaServer media;
  late _FakeMicBackend mic;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    engine = _FakeEngine();
    await engine.start();
    media = _FakeMediaServer();
    mic = _FakeMicBackend();
  });

  tearDown(() => engine.stop());

  ProviderContainer container({bool engineStarts = true, Process? process}) {
    final c = ProviderContainer(
      overrides: [
        mediaServerRemoteDataSourceProvider.overrideWithValue(media),
        radioMicBackendProvider.overrideWithValue(mic),
        radioDeskLauncherProvider.overrideWithValue(
          () async => engineStarts
              ? MixerEngineEndpoint(controlUri: engine.uri, process: process)
              : throw const MixerEngineNotInstalled(['C:/nowhere/kingdom_mixer.exe']),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('goLive requests a radiodesk URL and sends it', () async {
    final c = container();
    final desk = c.read(radioDeskControllerProvider.notifier);
    expect(await desk.ready, isTrue);
    await engine.connected;
    expect(c.read(radioDeskControllerProvider).engineRunning, isTrue);
    await desk.goLive();
    await _until(() => engine.sent('goLive').isNotEmpty);
    expect(media.streamKeys, ['radiodesk']);
    expect(engine.sent('goLive').single['url'], 'wss://media/api/live/ingest/radiodesk?sign=1');
  });

  test('needPublishUrl triggers a fresh URL', () async {
    final c = container();
    final desk = c.read(radioDeskControllerProvider.notifier);
    await desk.ready;
    await engine.connected;
    await desk.goLive();
    await _until(() => engine.sent('goLive').isNotEmpty);
    engine.send({'type': 'needPublishUrl'});
    await _until(() => engine.sent('goLive').length == 2);
    expect(engine.sent('goLive').last['url'], 'wss://media/api/live/ingest/radiodesk?sign=2');
    // Once the broadcast is ended, a late request is ignored.
    await desk.endBroadcast();
    expect(engine.sent('stopLive'), isNotEmpty);
    engine.send({'type': 'needPublishUrl'});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(engine.sent('goLive').length, 2);
  });

  test('state event replaces strips', () async {
    final c = container();
    final desk = c.read(radioDeskControllerProvider.notifier);
    await desk.ready;
    await engine.connected;
    engine.send(_state([_strip('s1', 'Mic 1'), _strip('s2', 'Mic 2')]));
    await _until(() => c.read(radioDeskControllerProvider).strips.length == 2);
    engine.send(_state([_strip('s2', 'Mic 2')], live: 'live'));
    await _until(() => c.read(radioDeskControllerProvider).strips.length == 1);
    final RadioDeskState state = c.read(radioDeskControllerProvider);
    expect(state.strips.single.name, 'Mic 2');
    expect(state.live.status, DeskLiveStatus.live);
  });

  test('meters stream separately from state', () async {
    final c = container();
    final desk = c.read(radioDeskControllerProvider.notifier);
    await desk.ready;
    await engine.connected;
    final Future<DeskMeters> first = desk.meters.first;
    engine.send({
      'type': 'meters',
      'strips': {
        's1': {'rmsDb': -20, 'peakDb': -12, 'gateDb': 0, 'grDb': -3, 'duckDb': 0},
      },
      'master': {'rmsDb': -18, 'peakDb': -9, 'limiterGrDb': 0},
    });
    final DeskMeters m = await first.timeout(const Duration(seconds: 5));
    expect(m.strips['s1']!.grDb, -3);
    expect(m.masterPeakDb, -9);
  });

  test('addInput sends channels mono 3 for a split pick', () async {
    final c = container();
    final desk = c.read(radioDeskControllerProvider.notifier);
    await desk.ready;
    await engine.connected;
    await _until(() => c.read(radioDeskControllerProvider).inputs.isNotEmpty);
    final DeskInput umc = c.read(radioDeskControllerProvider).inputs.single;
    await desk.addInput(umc, const ChannelPickChoice.mono(3), DeskPreset.studioMic);
    final Map<String, dynamic> add = engine.sent('addStrip').single;
    expect(add['source'], {
      'kind': 'device',
      'deviceId': 'umc',
      'channels': {'mono': 3},
    });
    expect(add['preset'], 'studioMic');
    expect(add['name'], 'IN 1-4 (UMC404HD) · ch 4');
  });

  test("the mic's Go live uses the desk when it runs", () async {
    final c = container();
    await c.read(radioDeskControllerProvider.notifier).ready;
    await engine.connected;
    final mics = c.read(radioMicControllerProvider.notifier);
    await mics.goLive();
    await _until(() => engine.sent('goLive').isNotEmpty);
    expect(media.streamKeys, ['radiodesk']);
    expect(mic.started, isEmpty);
    engine.send(_state([], live: 'live'));
    await _until(() => c.read(radioMicControllerProvider).status == RadioMicStatus.live);
    await mics.endBroadcast();
    expect(engine.sent('stopLive'), isNotEmpty);
    expect(c.read(radioMicControllerProvider).status, RadioMicStatus.off);
  });

  test('engine start failure falls back to the plain mic with a problem message', () async {
    final c = container(engineStarts: false);
    final desk = c.read(radioDeskControllerProvider.notifier);
    expect(await desk.ready, isFalse);
    expect(c.read(radioDeskControllerProvider).engineRunning, isFalse);
    expect(c.read(radioDeskControllerProvider).problem, contains("sound desk couldn't start"));

    final mics = c.read(radioMicControllerProvider.notifier);
    await _until(() => c.read(radioMicControllerProvider).input != null);
    await mics.goLive();
    await _until(() => c.read(radioMicControllerProvider).status == RadioMicStatus.live);
    expect(media.streamKeys, ['radio']);
    expect(mic.started.single, contains('/radio?'));
    expect(c.read(radioMicControllerProvider).problem, contains('without the sound desk'));
    await mics.endBroadcast();
  });

  test('engine exit mid-broadcast hands the presenter to the plain mic', () async {
    // Stands in for kingdom_mixer.exe: alive until killed.
    final Process process = await Process.start('cmd', ['/q']);
    addTearDown(process.kill);
    final c = container(process: process);
    final desk = c.read(radioDeskControllerProvider.notifier);
    expect(await desk.ready, isTrue);
    await engine.connected;
    final mics = c.read(radioMicControllerProvider.notifier);
    await _until(() => c.read(radioMicControllerProvider).input != null);
    await mics.goLive();
    await _until(() => engine.sent('goLive').isNotEmpty);
    engine.send(_state([], live: 'live'));
    await _until(() => c.read(radioMicControllerProvider).status == RadioMicStatus.live);

    process.kill();
    await _until(() => mic.started.isNotEmpty);
    expect(media.streamKeys, ['radiodesk', 'radio']);
    expect(c.read(radioDeskControllerProvider).live.status, DeskLiveStatus.off);
    await _until(() => c.read(radioMicControllerProvider).status == RadioMicStatus.live);
    expect(c.read(radioMicControllerProvider).problem, contains('without the sound desk'));
    expect(await desk.ready, isFalse);
    await mics.endBroadcast();
  });
}
