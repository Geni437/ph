import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../live_church/domain/entities/tv_channel.dart';
import '../../../live_church/presentation/providers/media_server_provider.dart';
import '../../../live_production/data/mixer_engine_launcher.dart';
import '../../data/desk_media_cache.dart';
import '../../data/radio_desk_client.dart';
import '../../data/radio_desk_protocol.dart';

/// The desk engine's control port: beside the Studio's 9001, so both can run.
const int radioDeskControlPort = 9011;

/// Starts `kingdom_mixer --mode radio` (tests point it at a stand-in).
final Provider<Future<MixerEngineEndpoint> Function()> radioDeskLauncherProvider = Provider(
  (ref) =>
      () => const MixerEngineLauncher(controlPort: radioDeskControlPort).launch(mode: 'radio'),
);

/// A local copy of a library item for the desk to play (the engine plays
/// files, not URLs).
final Provider<Future<String> Function(MediaServerItem item)> radioDeskMediaPathProvider = Provider(
  (ref) => ref.read(deskMediaCacheProvider).pathFor,
);

class RadioDeskState {
  const RadioDeskState({
    this.engineRunning = false,
    this.stopped = false,
    this.strips = const [],
    this.master = const DeskMaster(),
    this.monitor = const DeskMonitor(),
    this.live = const DeskLive(),
    this.problem,
    this.inputs = const [],
    this.outputs = const [],
  });

  /// The engine is up and connected.
  final bool engineRunning;

  /// The engine process ended: the desk is gone until the Radio reopens.
  final bool stopped;
  final List<DeskStrip> strips;
  final DeskMaster master;
  final DeskMonitor monitor;
  final DeskLive live;

  /// The last thing that went wrong, for the presenter.
  final String? problem;
  final List<DeskInput> inputs;
  final List<DeskOutput> outputs;

  RadioDeskState copyWith({
    bool? engineRunning,
    bool? stopped,
    List<DeskStrip>? strips,
    DeskMaster? master,
    DeskMonitor? monitor,
    DeskLive? live,
    String? problem,
    bool clearProblem = false,
    List<DeskInput>? inputs,
    List<DeskOutput>? outputs,
  }) => RadioDeskState(
    engineRunning: engineRunning ?? this.engineRunning,
    stopped: stopped ?? this.stopped,
    strips: strips ?? this.strips,
    master: master ?? this.master,
    monitor: monitor ?? this.monitor,
    live: live ?? this.live,
    problem: clearProblem ? null : (problem ?? this.problem),
    inputs: inputs ?? this.inputs,
    outputs: outputs ?? this.outputs,
  );
}

/// The radio sound desk: starts its engine with the app's Radio, mirrors its
/// state, and sends the presenter's changes. Going live publishes the
/// desk's master as `radiodesk`; a dropped connection gets a fresh signed
/// address until the presenter ends the broadcast.
class RadioDeskController extends Notifier<RadioDeskState> {
  static const Duration _retryEvery = Duration(seconds: 3);
  static const Duration _startTimeout = Duration(seconds: 15);

  RadioDeskClient? _client;
  MixerEngineEndpoint? _endpoint;
  StreamSubscription<DeskEvent>? _events;
  final StreamController<DeskMeters> _meters = StreamController.broadcast();
  final Completer<bool> _ready = Completer();
  Timer? _retry;
  Timer? _startTimer;
  bool _wantLive = false;

  /// About 10 a second; kept out of [state] so meters don't rebuild the desk.
  Stream<DeskMeters> get meters => _meters.stream;

  /// True once the engine answers; false if it can't start.
  Future<bool> get ready => state.stopped ? Future.value(false) : _ready.future;

  @override
  RadioDeskState build() {
    ref.onDispose(() {
      _retry?.cancel();
      _startTimer?.cancel();
      unawaited(_events?.cancel());
      unawaited(_client?.close());
      _endpoint?.process?.kill();
      unawaited(_meters.close());
      _settle(false);
    });
    unawaited(_start());
    return const RadioDeskState();
  }

  void _settle(bool ok) {
    if (!_ready.isCompleted) _ready.complete(ok);
  }

  Future<void> _start() async {
    final MixerEngineEndpoint endpoint;
    try {
      endpoint = await ref.read(radioDeskLauncherProvider)();
    } on Object catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(problem: "The sound desk couldn't start: ${_describeStart(error)}");
      _settle(false);
      return;
    }
    if (!ref.mounted) {
      endpoint.process?.kill();
      return;
    }
    _endpoint = endpoint;
    final client = RadioDeskClient(endpoint.controlUri);
    _client = client;
    _events = client.events.listen(_onEvent);
    client.start();
    unawaited(
      endpoint.process?.exitCode.then((code) {
        if (!ref.mounted) return;
        final String tail = endpoint.recentLog.isEmpty ? '' : ': ${endpoint.recentLog.last}';
        final String why = 'The sound desk stopped (code $code)$tail';
        // Nothing reaches air any more: say so, and let the mic take over.
        _wantLive = false;
        _retry?.cancel();
        state = state.copyWith(
          engineRunning: false,
          stopped: true,
          live: DeskLive(error: state.live.status == DeskLiveStatus.off ? null : why),
          problem: why,
        );
        _settle(false);
      }),
    );
    _startTimer = Timer(_startTimeout, () {
      if (_ready.isCompleted || !ref.mounted) return;
      state = state.copyWith(problem: "The sound desk couldn't start: it didn't answer");
      _settle(false);
    });
  }

  void _onEvent(DeskEvent event) {
    if (!ref.mounted) return;
    switch (event) {
      case DeskConnected():
        state = state.copyWith(engineRunning: true, clearProblem: true);
        _settle(true);
        unawaited(refreshDevices());
      case DeskDisconnected():
        state = state.copyWith(engineRunning: false);
      case DeskStateEvent(:final snapshot):
        state = state.copyWith(
          strips: snapshot.strips,
          master: snapshot.master,
          monitor: snapshot.monitor,
          live: snapshot.live,
        );
      case DeskMetersEvent(:final meters):
        if (!_meters.isClosed) _meters.add(meters);
      case DeskNeedPublishUrl():
        if (_wantLive) unawaited(_publish());
    }
  }

  Future<DeskReply> _send(Map<String, dynamic> command) async {
    final RadioDeskClient? client = _client;
    final DeskReply reply = client == null
        ? const DeskReply(ok: false, error: "The sound desk isn't running")
        : await client.request(command);
    if (!reply.ok && ref.mounted) state = state.copyWith(problem: reply.error);
    return reply;
  }

  /// Rescans the PC's sound inputs and outputs.
  Future<void> refreshDevices() async {
    final DeskReply inputs = await _send({'type': 'listInputs'});
    final DeskReply outputs = await _send({'type': 'listOutputs'});
    if (!ref.mounted) return;
    state = state.copyWith(
      inputs: ((inputs.data?['inputs'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(DeskInput.fromJson)
          .toList(),
      outputs: ((outputs.data?['outputs'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(DeskOutput.fromJson)
          .toList(),
    );
  }

  /// Adds a strip for an input (or some of its channels); returns its id.
  Future<String?> addInput(DeskInput input, ChannelPickChoice pick, DeskPreset preset) async {
    final String name = switch (pick) {
      StereoPick() => input.name,
      MonoPick(:final channel) => '${input.name} · ch ${channel + 1}',
      PairPick(:final left, :final right) => '${input.name} · ch ${left + 1}-${right + 1}',
    };
    final DeskReply reply = await _send({
      'type': 'addStrip',
      'name': name,
      'source': {'kind': 'device', 'deviceId': input.id, 'channels': pick.toJson()},
      'preset': preset.name,
    });
    return reply.data?['stripId'] as String?;
  }

  /// Adds a player strip for library audio; returns its id.
  Future<String?> addPlayer() async {
    final DeskReply reply = await _send({
      'type': 'addStrip',
      'name': 'Player',
      'source': {'kind': 'player'},
      'preset': DeskPreset.music.name,
    });
    return reply.data?['stripId'] as String?;
  }

  Future<void> removeStrip(String id) => _send({'type': 'removeStrip', 'stripId': id});

  Future<void> updateStrip(String id, StripSettingsPatch patch) =>
      _send({'type': 'setStrip', 'stripId': id, 'settings': patch.toJson()});

  Future<void> setMaster(double db) => _send({'type': 'setMaster', 'db': db});

  Future<void> setEffects(double reverb, int echoMs) =>
      _send({'type': 'setEffects', 'reverb': reverb, 'echoMs': echoMs});

  /// Headphones: a Windows output, or null for off.
  Future<void> setMonitor(String? deviceId) => _send({'type': 'setMonitor', 'deviceId': deviceId});

  Future<void> playerPlay(String id) => _send({'type': 'playerPlay', 'stripId': id});

  Future<void> playerPause(String id) => _send({'type': 'playerPause', 'stripId': id});

  /// Beds loop; a track plays once.
  Future<void> playerLoop(String id, {required bool loop}) =>
      _send({'type': 'playerLoop', 'stripId': id, 'loop': loop});

  Future<void> playerSeek(String id, double seconds) =>
      _send({'type': 'playerSeek', 'stripId': id, 'seconds': seconds});

  /// Plays a library item on the desk's player strip (made if there's none).
  Future<void> playOnDesk(MediaServerItem item, {bool loop = false}) async {
    final String path;
    try {
      path = await ref.read(radioDeskMediaPathProvider)(item);
    } on Object catch (error) {
      if (ref.mounted) state = state.copyWith(problem: "Couldn't get ${item.title}: ${_describe(error)}");
      return;
    }
    String? id = state.strips.where((s) => s.isPlayer && !s.isCart).firstOrNull?.id;
    id ??= await addPlayer();
    if (id == null) return;
    final DeskReply loaded = await _send({
      'type': 'playerLoad',
      'stripId': id,
      'path': path,
      'title': item.title,
      'loop': loop,
    });
    if (loaded.ok) await playerPlay(id);
  }

  /// Plays a jingle once into the desk, cutting the previous one.
  Future<void> fireCart(MediaServerItem item) async {
    final String path;
    try {
      path = await ref.read(radioDeskMediaPathProvider)(item);
    } on Object catch (error) {
      if (ref.mounted) state = state.copyWith(problem: "Couldn't get ${item.title}: ${_describe(error)}");
      return;
    }
    await _send({'type': 'cart', 'path': path, 'title': item.title});
  }

  Future<void> cartStop() => _send({'type': 'cartStop'});

  Future<void> goLive() async {
    _wantLive = true;
    state = state.copyWith(clearProblem: true);
    await _publish();
  }

  Future<void> _publish() async {
    _retry?.cancel();
    if (!_wantLive || !ref.mounted) return;
    try {
      final target = await ref.read(mediaServerRemoteDataSourceProvider).requestLivePublishUrl(streamKey: 'radiodesk');
      final String? url = target.wsUrl;
      if (url == null) throw StateError('The media server has no WebSocket publish address');
      if (!_wantLive || !ref.mounted) return;
      final DeskReply reply = await _send({'type': 'goLive', 'url': url});
      if (!reply.ok) throw StateError(reply.error ?? 'The sound desk refused to go live');
    } on Object catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(problem: _describe(error));
      if (_wantLive) _retry = Timer(_retryEvery, () => unawaited(_publish()));
    }
  }

  Future<void> endBroadcast() async {
    _wantLive = false;
    _retry?.cancel();
    await _send({'type': 'stopLive'});
  }

  static String _describeStart(Object error) => switch (error) {
    MixerEngineNotInstalled() => 'the sound engine (kingdom_mixer.exe) is not installed',
    MixerEngineFailedToStart(:final reason) => reason,
    _ => '$error',
  };

  static String _describe(Object error) {
    if (error is StateError) return error.message;
    final String text = error.toString();
    if (text.contains('401') || text.contains('403')) return "The media server refused this app's token";
    if (text.contains('503')) return 'Live publishing is not set up on the media server';
    if (text.contains('SocketException') || text.contains('reach')) return "Couldn't reach the media server";
    return text;
  }
}

final NotifierProvider<RadioDeskController, RadioDeskState> radioDeskControllerProvider =
    NotifierProvider<RadioDeskController, RadioDeskState>(RadioDeskController.new);
