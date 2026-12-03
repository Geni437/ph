import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../live_church/presentation/providers/media_server_provider.dart';
import '../../../radio_desk/data/radio_desk_protocol.dart';
import '../../../radio_desk/presentation/providers/radio_desk_controller.dart';
import '../../data/radio_mic_broadcaster.dart';

enum RadioMicStatus { off, starting, live, reconnecting }

class RadioMicState {
  const RadioMicState({
    this.inputs,
    this.inputId,
    this.status = RadioMicStatus.off,
    this.since,
    this.problem,
  });

  /// The PC's sound inputs; null while still looking.
  final List<RadioInput>? inputs;
  final String? inputId;
  final RadioMicStatus status;

  /// When this broadcast started, for the on-air clock.
  final DateTime? since;

  /// The last thing that went wrong, for the presenter.
  final String? problem;

  RadioInput? get input => inputs?.where((i) => i.id == inputId).firstOrNull;

  RadioMicState copyWith({
    List<RadioInput>? inputs,
    String? inputId,
    RadioMicStatus? status,
    DateTime? since,
    String? problem,
    bool clearSince = false,
    bool clearProblem = false,
  }) => RadioMicState(
    inputs: inputs ?? this.inputs,
    inputId: inputId ?? this.inputId,
    status: status ?? this.status,
    since: clearSince ? null : (since ?? this.since),
    problem: clearProblem ? null : (problem ?? this.problem),
  );
}

/// The plain microphone broadcast (GStreamer's tools sending one input as
/// `radio`), used when the sound desk can't start.
class RadioMicBackend {
  const RadioMicBackend();

  Future<List<RadioInput>> listInputs() => RadioMicBroadcaster.listInputs();

  RadioMicBroadcaster create(void Function(String reason) onEnded) => RadioMicBroadcaster(onEnded: onEnded);
}

final Provider<RadioMicBackend> radioMicBackendProvider = Provider((ref) => const RadioMicBackend());

/// The admin's "Go live on the radio". Goes through the sound desk (its
/// master, as `radiodesk`) when the desk runs; otherwise it broadcasts the
/// chosen input directly, as before, and says the desk isn't in use. Keeps
/// the broadcast up: if the connection drops it reconnects with a fresh
/// signed address until the presenter ends it.
class RadioMicController extends Notifier<RadioMicState> {
  static const String _inputPref = 'radio.input';

  RadioMicBroadcaster? _broadcaster;
  bool _wanted = false;

  /// This broadcast goes through the sound desk.
  bool _viaDesk = false;
  ProviderSubscription<RadioDeskState>? _desk;

  /// Why the desk isn't in use, kept on screen for the whole broadcast.
  String? _fallback;

  @override
  RadioMicState build() {
    ref.onDispose(() {
      _wanted = false;
      _desk?.close();
      unawaited(_broadcaster?.stop());
    });
    // After build: loading reads and sets this notifier's state.
    unawaited(Future<void>.microtask(loadInputs));
    return const RadioMicState();
  }

  Future<void> loadInputs() async {
    state = RadioMicState(status: state.status, since: state.since, problem: state.problem);
    final List<RadioInput> inputs = await ref.read(radioMicBackendProvider).listInputs();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? remembered = prefs.getString(_inputPref);
    final String? pick = inputs.any((i) => i.id == remembered) ? remembered : defaultInput(inputs)?.id;
    state = state.copyWith(inputs: inputs, inputId: pick);
  }

  /// The input to offer before the presenter has picked one: a real
  /// microphone or sound desk, not a virtual device that only carries
  /// silence (Steam, VB-Audio and the like), else Windows' default.
  @visibleForTesting
  static RadioInput? defaultInput(List<RadioInput> inputs) {
    bool isVirtual(RadioInput i) => RegExp(
      r'steam streaming|virtual|vb-audio|cable output|voicemeeter|nvidia broadcast',
      caseSensitive: false,
    ).hasMatch(i.name);
    return inputs.where((i) => !i.name.startsWith('Default') && !isVirtual(i)).firstOrNull ??
        inputs.where((i) => i.name.startsWith('Default')).firstOrNull ??
        inputs.firstOrNull;
  }

  Future<void> selectInput(String id) async {
    state = state.copyWith(inputId: id);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_inputPref, id);
  }

  Future<void> goLive() async {
    _wanted = true;
    state = state.copyWith(status: RadioMicStatus.starting, since: DateTime.now(), clearProblem: true);
    final desk = ref.read(radioDeskControllerProvider.notifier);
    if (await desk.ready) {
      _viaDesk = true;
      _fallback = null;
      _desk ??= ref.listen(radioDeskControllerProvider, (_, next) => _mirror(next));
      await desk.goLive();
      return;
    }
    _viaDesk = false;
    await _fallBack(ref.read(radioDeskControllerProvider).problem ?? "The sound desk couldn't start");
  }

  /// Broadcasts the plain microphone (the path from before the desk).
  Future<void> _fallBack(String why) async {
    _fallback = '$why. Broadcasting the microphone without the sound desk.';
    final RadioInput? input = state.input;
    if (input == null) {
      _wanted = false;
      state = state.copyWith(
        status: RadioMicStatus.off,
        clearSince: true,
        problem: '$why, and no microphone was found.',
      );
      return;
    }
    state = state.copyWith(problem: _fallback);
    await _connect(input);
  }

  /// Follows the desk's broadcast while it carries this one.
  void _mirror(RadioDeskState desk) {
    if (!_viaDesk || !_wanted) return;
    if (desk.stopped) {
      // The desk's engine died mid-broadcast: keep the presenter on air.
      _viaDesk = false;
      unawaited(_fallBack(desk.problem ?? 'The sound desk stopped'));
      return;
    }
    final RadioMicStatus status = switch (desk.live.status) {
      DeskLiveStatus.live => RadioMicStatus.live,
      DeskLiveStatus.reconnecting => RadioMicStatus.reconnecting,
      DeskLiveStatus.connecting || DeskLiveStatus.off => RadioMicStatus.starting,
    };
    final String? problem = desk.live.error ?? (status == RadioMicStatus.live ? null : desk.problem);
    state = state.copyWith(status: status, problem: problem, clearProblem: problem == null);
  }

  Future<void> _connect(RadioInput input) async {
    if (!_wanted) return;
    final broadcaster = ref.read(radioMicBackendProvider).create((why) => unawaited(_dropped(input, why)));
    _broadcaster = broadcaster;
    try {
      final target = await ref.read(mediaServerRemoteDataSourceProvider).requestLivePublishUrl(streamKey: 'radio');
      await broadcaster.start(input, RadioPublishTarget(rtmpUrl: target.rtmpUrl, wsUrl: target.wsUrl));
      if (_wanted && _broadcaster == broadcaster) {
        state = state.copyWith(status: RadioMicStatus.live, problem: _fallback, clearProblem: _fallback == null);
      }
    } on Object catch (error) {
      await _dropped(input, error is StateError ? error.message : _describe(error));
    }
  }

  Future<void> _dropped(RadioInput input, String why) async {
    if (!_wanted) return;
    state = state.copyWith(status: RadioMicStatus.reconnecting, problem: _fallback == null ? why : '$_fallback $why');
    await Future<void>.delayed(const Duration(seconds: 3));
    await _connect(input);
  }

  Future<void> endBroadcast() async {
    _wanted = false;
    if (_viaDesk) {
      _viaDesk = false;
      await ref.read(radioDeskControllerProvider.notifier).endBroadcast();
    }
    _fallback = null;
    await _broadcaster?.stop();
    _broadcaster = null;
    state = state.copyWith(status: RadioMicStatus.off, clearSince: true, clearProblem: true);
  }

  static String _describe(Object error) {
    final String text = error.toString();
    if (text.contains('401') || text.contains('403')) return "The media server refused this app's token";
    if (text.contains('503')) return 'Live publishing is not set up on the media server';
    if (text.contains('SocketException') || text.contains('reach')) return "Couldn't reach the media server";
    return text;
  }
}

final NotifierProvider<RadioMicController, RadioMicState> radioMicControllerProvider =
    NotifierProvider<RadioMicController, RadioMicState>(RadioMicController.new);
