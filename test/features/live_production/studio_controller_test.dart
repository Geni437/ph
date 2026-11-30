import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/live_tv_segment_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/media_server_provider.dart';
import 'package:kingdom_platform/features/live_production/data/mixer_engine_launcher.dart';
import 'package:kingdom_platform/features/live_production/data/mixer_protocol.dart';
import 'package:kingdom_platform/features/live_production/presentation/providers/studio_controller.dart';

import 'support/fake_mixer_engine.dart';

Future<void> eventually(bool Function() condition, {String? reason}) async {
  for (var i = 0; i < 100; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  fail('timed out waiting${reason == null ? '' : ': $reason'}');
}

void main() {
  late FakeMixerEngine engine;
  late FakeMediaServer mediaServer;
  late FakeSegmentRepository segments;
  late ProviderContainer container;

  setUp(() async {
    engine = await FakeMixerEngine.start();
    mediaServer = FakeMediaServer();
    segments = FakeSegmentRepository();
    container = ProviderContainer(overrides: [
      mixerEngineLauncherProvider.overrideWithValue(
        () async => MixerEngineEndpoint(controlUri: engine.controlUri),
      ),
      mediaServerRemoteDataSourceProvider.overrideWithValue(mediaServer),
      liveTvSegmentRepositoryProvider.overrideWithValue(segments),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await engine.close();
  });

  Future<StudioController> connected() async {
    final controller = container.read(studioControllerProvider.notifier);
    await controller.start();
    await eventually(() => container.read(studioControllerProvider).engine == EngineStatus.connected,
        reason: 'connected');
    return controller;
  }

  test('connects with the launch key and asks for monitor frames', () async {
    await connected();
    expect(engine.lastKey, 'test-key');
    expect((await engine.nthCommand('previewFrames'))['fps'], 30);
  });

  test('renders engine state and decodes binary monitor frames', () async {
    await connected();
    engine
      ..sendJson(stateMessage(cameras: [camera('cam-a', 'Pulpit'), camera('cam-b', 'Wide')], program: 'cam-a'))
      ..sendBytes(MixerFrame.encode(MixerFrameKind.camera, 'cam-b', [0xFF, 0xD8, 1, 2, 3]))
      ..sendBytes(MixerFrame.encode(MixerFrameKind.program, '', [9, 9]));

    await eventually(() => container.read(studioControllerProvider).mixer != null, reason: 'state');
    final mixer = container.read(studioControllerProvider).mixer!;
    expect(mixer.cameras.map((c) => c.name), ['Pulpit', 'Wide']);
    expect(mixer.program, 'cam-a');
    expect(mixer.encoder, 'x264');

    await eventually(() => container.read(studioFramesProvider).length == 2, reason: 'frames');
    final frames = container.read(studioFramesProvider);
    expect(frames['cam-b'], [0xFF, 0xD8, 1, 2, 3]);
    expect(frames['program'], [9, 9]);
  });

  test('operator actions become protocol commands', () async {
    final controller = await connected();
    controller
      ..setPreview('cam-b')
      ..cut()
      ..auto(durationMs: 1500)
      ..fadeToBlack(on: true)
      ..lowerThird(visible: true, title: 'Pastor', subtitle: 'Sunday')
      ..audio(source: 'none')
      ..output(outputPresets.firstWhere((p) => p.output.height == 720).output)
      ..pairDevice('Camera 3');

    await engine.nthCommand('pairDevice');
    expect(engine.ofType('setPreview').single['cameraId'], 'cam-b');
    expect(engine.ofType('cut'), hasLength(1));
    expect(engine.ofType('auto').single['durationMs'], 1500);
    expect(engine.ofType('fadeToBlack').single['on'], isTrue);
    expect(engine.ofType('lowerThird').single['title'], 'Pastor');
    expect(engine.ofType('audio').single['source'], 'none');
    expect(engine.ofType('output').single['height'], 720);
    expect(engine.commands.every((c) => c['id'] != null), isTrue, reason: 'every command carries an id');
  });

  test('a paired message is exposed for the QR code', () async {
    await connected();
    engine.sendJson({'type': 'paired', 'name': 'Camera 3', 'token': 't', 'url': 'ws://192.168.178.68:9000/camera?token=t'});
    await eventually(() => container.read(studioControllerProvider).pairing != null);
    expect(container.read(studioControllerProvider).pairing!.url, endsWith('token=t'));
  });

  test('Go Live signs a URL, starts the push and switches Watch Live; needRtmpUrl re-signs', () async {
    final controller = await connected();
    await controller.goLive();

    final first = await engine.nthCommand('goLive');
    expect(first['rtmpUrl'], 'rtmp://relay/live/main?sign=1');
    expect(segments.segments.single.isLive, isTrue);
    expect(segments.segments.single.streamUrl, 'https://media-live.example/hls/live/main/index.m3u8');

    final next = engine.nthCommand('goLive', 2);
    engine.sendJson({'type': 'needRtmpUrl'});
    expect((await next)['rtmpUrl'], 'rtmp://relay/live/main?sign=2', reason: 'a fresh signature, not the old one');
    expect(mediaServer.publishUrlCalls, 2);

    await controller.stopLive();
    await engine.nthCommand('stopLive');
    expect(segments.segments.single.isLive, isFalse);

    // After Stop, a late needRtmpUrl must not restart the stream.
    engine.sendJson({'type': 'needRtmpUrl'});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(mediaServer.publishUrlCalls, 2);
  });

  test('Go Live publishes over RTMP when the relay is reachable', () async {
    final ServerSocket relay = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(relay.close);
    relay.listen((s) => s.destroy());
    mediaServer
      ..rtmpBase = 'rtmp://127.0.0.1:${relay.port}'
      ..wsUrl = 'wss://media-api.example/api/live/ingest/main';
    final controller = await connected();
    await controller.goLive();
    expect((await engine.nthCommand('goLive'))['rtmpUrl'], startsWith('rtmp://127.0.0.1:${relay.port}/live/main'));
  });

  test("Go Live falls back to the WebSocket route when the relay's RTMP port is unreachable", () async {
    // A port nothing listens on: the office/other-network case.
    final ServerSocket closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final int deadPort = closed.port;
    await closed.close();
    mediaServer
      ..rtmpBase = 'rtmp://127.0.0.1:$deadPort'
      ..wsUrl = 'wss://media-api.example/api/live/ingest/main';
    final controller = await connected();
    await controller.goLive();
    expect((await engine.nthCommand('goLive'))['rtmpUrl'], 'wss://media-api.example/api/live/ingest/main?sign=1');
  });

  test('a server that is not set up for live (503) gives a clear message and no push', () async {
    final controller = await connected();
    mediaServer.failWithStatus = 503;
    await controller.goLive();
    expect(container.read(studioControllerProvider).notice, contains("isn't set up for live streaming"));
    expect(engine.ofType('goLive'), isEmpty);
    expect(segments.segments, isEmpty);
  });

  test('a missing engine reports not installed instead of throwing', () async {
    final missing = ProviderContainer(overrides: [
      mixerEngineLauncherProvider.overrideWithValue(
        () async => throw const MixerEngineNotInstalled([r'C:\nowhere\kingdom_mixer.exe']),
      ),
    ]);
    addTearDown(missing.dispose);
    await missing.read(studioControllerProvider.notifier).start();
    final session = missing.read(studioControllerProvider);
    expect(session.engine, EngineStatus.notInstalled);
    expect(session.engineMessage, contains('kingdom_mixer.exe'));
  });

  test('frame decoding rejects short or unknown frames', () {
    expect(MixerFrame.decode(utf8.encode('short')), isNull);
    final bad = MixerFrame.encode(MixerFrameKind.camera, 'x', [1])..[0] = 7;
    expect(MixerFrame.decode(bad), isNull);
    final ok = MixerFrame.decode(MixerFrame.encode(MixerFrameKind.preview, 'ignored', [5]))!;
    expect(ok.key, 'preview');
  });
}
