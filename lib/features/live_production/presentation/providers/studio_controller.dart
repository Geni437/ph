import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/live_tv_segment_repository_impl.dart';
import '../../../church_hub/domain/entities/live_tv_segment.dart';
import '../../../church_hub/presentation/providers/live_tv_segments_provider.dart';
import '../../../live_church/presentation/providers/media_server_provider.dart';
import '../../data/mixer_engine_client.dart';
import '../../data/mixer_engine_launcher.dart';
import '../../data/mixer_protocol.dart';

part 'studio_controller.g.dart';

enum EngineStatus { idle, notInstalled, starting, connecting, connected, failed }

class StudioSession {
  const StudioSession({
    this.engine = EngineStatus.idle,
    this.engineMessage,
    this.mixer,
    this.pairing,
    this.notice,
    this.requestingLive = false,
    this.hlsUrl,
    this.localDevices,
  });

  final EngineStatus engine;

  /// Why the engine isn't usable (not installed, crashed), for the operator.
  final String? engineMessage;

  /// The engine's latest `state`; null until the first one arrives.
  final MixerState? mixer;

  /// The most recent pairing; the screen shows it as a QR code.
  final MixerPairing? pairing;

  /// A one-off problem to show (e.g. the server refused to sign the publish URL).
  final String? notice;

  /// Fetching a signed publish URL for Go Live.
  final bool requestingLive;

  /// What members watch while live; set by Go Live.
  final String? hlsUrl;

  /// The PC's capture devices, once `listLocalDevices` has answered.
  final LocalCaptureDevices? localDevices;

  StudioSession copyWith({
    EngineStatus? engine,
    String? engineMessage,
    MixerState? mixer,
    MixerPairing? pairing,
    String? notice,
    bool? requestingLive,
    String? hlsUrl,
    LocalCaptureDevices? localDevices,
    bool clearLocalDevices = false,
    bool clearEngineMessage = false,
    bool clearPairing = false,
    bool clearNotice = false,
  }) {
    return StudioSession(
      engine: engine ?? this.engine,
      engineMessage: clearEngineMessage ? null : (engineMessage ?? this.engineMessage),
      mixer: mixer ?? this.mixer,
      pairing: clearPairing ? null : (pairing ?? this.pairing),
      notice: clearNotice ? null : (notice ?? this.notice),
      requestingLive: requestingLive ?? this.requestingLive,
      hlsUrl: hlsUrl ?? this.hlsUrl,
      localDevices: clearLocalDevices ? null : (localDevices ?? this.localDevices),
    );
  }
}

/// How the engine is started; tests replace this with a stand-in server.
@Riverpod(keepAlive: true)
Future<MixerEngineEndpoint> Function() mixerEngineLauncher(Ref ref) {
  return const MixerEngineLauncher().launch;
}

/// Latest monitor JPEGs by key (`program`, `preview`, or a camera deviceId).
/// Separate from [StudioController] so 30 fps of frames doesn't rebuild the
/// whole producer screen.
@Riverpod(keepAlive: true)
class StudioFrames extends _$StudioFrames {
  @override
  Map<String, Uint8List> build() => const {};

  void put(MixerFrame frame) => state = {...state, frame.key: frame.jpeg};
}

/// Drives `kingdom_mixer` (mixer/PROTOCOL.md §2): launches it, keeps the
/// control socket open, and turns operator actions into commands.
@Riverpod(keepAlive: true)
class StudioController extends _$StudioController {
  MixerEngineClient? _client;
  MixerEngineEndpoint? _endpoint;
  StreamSubscription<MixerEvent>? _events;

  /// Go Live was pressed and Stop wasn't: a `needRtmpUrl` means re-sign and resume.
  bool _wantLive = false;

  @override
  StudioSession build() {
    ref.onDispose(_shutdown);
    return const StudioSession();
  }

  bool get _active =>
      state.engine == EngineStatus.starting ||
      state.engine == EngineStatus.connecting ||
      state.engine == EngineStatus.connected;

  /// Launches the engine and connects; does nothing if that's already under way.
  Future<void> start() async {
    if (_active) return;
    await _shutdown();
    state = state.copyWith(engine: EngineStatus.starting, clearEngineMessage: true);
    final MixerEngineEndpoint endpoint;
    try {
      endpoint = await ref.read(mixerEngineLauncherProvider)();
    } on MixerEngineNotInstalled catch (error) {
      state = state.copyWith(
        engine: EngineStatus.notInstalled,
        engineMessage:
            'The mixer engine (kingdom_mixer.exe) is not installed on this computer.\n'
            'Looked in: ${error.searched.join('\n')}',
      );
      return;
    } on Object catch (error) {
      state = state.copyWith(engine: EngineStatus.failed, engineMessage: '$error');
      return;
    }

    _endpoint = endpoint;
    final client = MixerEngineClient(endpoint.controlUri);
    _client = client;
    _events = client.events.listen(_onEvent);
    client.start();
    state = state.copyWith(engine: EngineStatus.connecting);

    unawaited(
      endpoint.process?.exitCode.then((code) {
        if (_endpoint != endpoint) return;
        final String tail = endpoint.recentLog.isEmpty ? '' : '\n${endpoint.recentLog.join('\n')}';
        state = state.copyWith(
          engine: EngineStatus.failed,
          engineMessage: 'The mixer engine stopped (exit code $code).$tail',
        );
        unawaited(_shutdown());
      }),
    );
  }

  void _onEvent(MixerEvent event) {
    switch (event) {
      case MixerConnected():
        state = state.copyWith(engine: EngineStatus.connected);
        // Program and Preview as smooth video; the engine keeps the multiview
        // tiles at 5 fps whatever this asks for.
        previewFrames(30);
      case MixerDisconnected():
        state = state.copyWith(engine: EngineStatus.connecting);
      case MixerStateEvent(:final state):
        this.state = this.state.copyWith(mixer: state);
      case MixerFrameEvent(:final frame):
        ref.read(studioFramesProvider.notifier).put(frame);
      case MixerPairedEvent(:final pairing):
        state = state.copyWith(pairing: pairing);
      case MixerLocalDevicesEvent(:final devices):
        state = state.copyWith(localDevices: devices);
      case MixerNeedRtmpUrlEvent():
        if (_wantLive) unawaited(_sendFreshPublishUrl());
      case MixerAckEvent(:final ok, :final error):
        if (!ok && error != null) state = state.copyWith(notice: error);
    }
  }

  bool _send(Map<String, dynamic> command) => _client?.send(command) ?? false;

  void setPreview(String deviceId) => _send({'type': 'setPreview', 'cameraId': deviceId});

  void cut() => _send({'type': 'cut'});

  void auto({int durationMs = 800}) => _send({'type': 'auto', 'durationMs': durationMs});

  void fadeToBlack({required bool on}) => _send({'type': 'fadeToBlack', 'on': on});

  /// [color] is `#RRGGBB`; left null, the strap keeps its current colour.
  void lowerThird({required bool visible, required String title, required String subtitle, String? color}) => _send({
    'type': 'lowerThird',
    'visible': visible,
    'title': title,
    'subtitle': subtitle,
    'color': ?color,
  });

  /// Shows, hides or changes the logo. Only the fields given change; [path]
  /// is a PNG or JPEG on this computer, [size] the logo's share of the
  /// picture width.
  void logo({required bool visible, String? path, String? position, double? size}) => _send({
    'type': 'logo',
    'visible': visible,
    'path': ?path,
    'position': ?position,
    'size': ?size,
  });

  void title({required bool visible, required String title, required String subtitle, String? color}) => _send({
    'type': 'title',
    'visible': visible,
    'title': title,
    'subtitle': subtitle,
    'color': ?color,
  });

  /// [handles] e.g. `Instagram @awakencity`; [position] a corner.
  void social({required bool visible, List<String>? handles, String? position, String? color}) => _send({
    'type': 'social',
    'visible': visible,
    'handles': ?handles,
    'position': ?position,
    'color': ?color,
  });

  /// [position] top or bottom; [speed] 1 slow, 2 normal, 3 fast.
  void ticker({required bool visible, String? text, String? position, int? speed, String? color}) => _send({
    'type': 'ticker',
    'visible': visible,
    'text': ?text,
    'position': ?position,
    'speed': ?speed,
    'color': ?color,
  });

  void audio({required String source, double gainDb = 0}) =>
      _send({'type': 'audio', 'source': source, 'gainDb': gainDb});

  void output(MixerOutput output) => _send(output.toCommand());

  void pairDevice(String name) => _send({'type': 'pairDevice', 'name': name});

  void revokeDevice(String deviceId) => _send({'type': 'revokeDevice', 'deviceId': deviceId});

  /// Asks the engine for the PC's cameras, capture cards and microphones;
  /// the answer lands in [StudioSession.localDevices].
  void listLocalDevices() {
    state = state.copyWith(clearLocalDevices: true);
    _send({'type': 'listLocalDevices'});
  }

  /// Adds a USB camera or capture card on this PC as a camera.
  void addLocalCamera({required String name, required String videoPath, String? audioId}) => _send({
    'type': 'addLocalCamera',
    'name': name,
    'videoPath': videoPath,
    'audioId': ?audioId,
  });

  void removeLocalCamera(String deviceId) => _send({'type': 'removeLocalCamera', 'deviceId': deviceId});

  void previewFrames(int fps) => _send({'type': 'previewFrames', 'fps': fps});

  void clearPairing() => state = state.copyWith(clearPairing: true);

  void clearNotice() => state = state.copyWith(clearNotice: true);

  /// Signs a publish URL on the server, starts the engine's RTMP push, and
  /// points the members app's Watch Live at the stream.
  Future<void> goLive() async {
    _wantLive = true;
    final String? hlsUrl = await _sendFreshPublishUrl();
    if (hlsUrl == null) {
      _wantLive = false;
      return;
    }
    final result = await ref
        .read(liveTvSegmentRepositoryProvider)
        .createAndGoLive(
          title: 'Live service',
          streamUrl: hlsUrl,
        );
    ref.invalidate(liveTvSegmentsProvider);
    result.fold(
      (failure) => state = state.copyWith(
        notice:
            "Streaming to the server, but the members app wasn't switched to it "
            '(Watch Live). Start it from Live TV → Live Stream instead.',
      ),
      (_) {},
    );
  }

  /// Fetches a fresh signed URL and sends `goLive`. Returns the HLS URL, or
  /// null after reporting why it failed. Called for Go Live and on every
  /// `needRtmpUrl`, because signatures expire within minutes.
  Future<String?> _sendFreshPublishUrl() async {
    state = state.copyWith(requestingLive: true, clearNotice: true);
    try {
      final urls = await ref.read(mediaServerRemoteDataSourceProvider).requestLivePublishUrl();
      final String publishUrl = await _choosePublishRoute(urls.rtmpUrl, urls.wsUrl);
      if (!_send({'type': 'goLive', 'rtmpUrl': publishUrl})) {
        state = state.copyWith(notice: 'The mixer engine is not connected.');
        return null;
      }
      state = state.copyWith(hlsUrl: urls.hlsUrl);
      return urls.hlsUrl;
    } on DioException catch (error) {
      state = state.copyWith(notice: _publishUrlError(error));
      return null;
    } finally {
      state = state.copyWith(requestingLive: false);
    }
  }

  /// RTMP straight to the relay when this laptop can reach it (the server's own
  /// network); otherwise the WebSocket route through the API's public host,
  /// which works from any network. Checked on every (re)connect, so moving
  /// between networks mid-service picks the right route on the next reconnect.
  static Future<String> _choosePublishRoute(String rtmpUrl, String? wsUrl) async {
    if (wsUrl == null) return rtmpUrl;
    final Uri rtmp = Uri.parse(rtmpUrl);
    try {
      final Socket socket = await Socket.connect(
        rtmp.host,
        rtmp.hasPort ? rtmp.port : 1935,
        timeout: const Duration(milliseconds: 1500),
      );
      socket.destroy();
      return rtmpUrl;
    } on Object {
      return wsUrl;
    }
  }

  static String _publishUrlError(DioException error) {
    return switch (error.response?.statusCode) {
      401 || 403 => "The media server refused this build's admin token, so it can't go live.",
      503 =>
        "The media server isn't set up for live streaming yet "
            '(LIVE_RTMP_BASE, LIVE_HLS_BASE and RTMP_PUBLISH_SECRET in its start-api.bat).',
      400 => 'The media server rejected the stream key.',
      null => "Couldn't reach the media server to start the stream.",
      final int code => 'The media server returned an error ($code) when starting the stream.',
    };
  }

  /// Stops the push and ends the members app's live segment for this stream.
  Future<void> stopLive() async {
    _wantLive = false;
    _send({'type': 'stopLive'});
    final String? hlsUrl = state.hlsUrl;
    if (hlsUrl == null) return;
    final repository = ref.read(liveTvSegmentRepositoryProvider);
    final result = await repository.getSegments();
    final List<LiveTvSegment> segments = result.fold((_) => const [], (segments) => segments);
    for (final segment in segments) {
      if (segment.isLive && segment.streamUrl == hlsUrl) {
        await repository.archiveSegment(segment.id);
      }
    }
    ref.invalidate(liveTvSegmentsProvider);
  }

  Future<void> _shutdown() async {
    await _events?.cancel();
    _events = null;
    final client = _client;
    _client = null;
    await client?.close();
    final endpoint = _endpoint;
    _endpoint = null;
    endpoint?.process?.kill();
  }
}
