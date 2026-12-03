import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../live_church/presentation/providers/media_server_provider.dart';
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

/// The admin's "Go live on the radio" from a microphone or sound desk. Keeps
/// the broadcast up: if the connection drops it reconnects with a fresh
/// signed address until the presenter ends it.
class RadioMicController extends Notifier<RadioMicState> {
  static const String _inputPref = 'radio.input';

  RadioMicBroadcaster? _broadcaster;
  bool _wanted = false;

  @override
  RadioMicState build() {
    ref.onDispose(() {
      _wanted = false;
      unawaited(_broadcaster?.stop());
    });
    unawaited(loadInputs());
    return const RadioMicState();
  }

  Future<void> loadInputs() async {
    state = RadioMicState(status: state.status, since: state.since, problem: state.problem);
    final List<RadioInput> inputs = await RadioMicBroadcaster.listInputs();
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
    final RadioInput? input = state.input;
    if (input == null) return;
    _wanted = true;
    state = state.copyWith(status: RadioMicStatus.starting, since: DateTime.now(), clearProblem: true);
    await _connect(input);
  }

  Future<void> _connect(RadioInput input) async {
    if (!_wanted) return;
    final broadcaster = RadioMicBroadcaster(onEnded: (why) => unawaited(_dropped(input, why)));
    _broadcaster = broadcaster;
    try {
      final target = await ref.read(mediaServerRemoteDataSourceProvider).requestLivePublishUrl(streamKey: 'radio');
      await broadcaster.start(input, RadioPublishTarget(rtmpUrl: target.rtmpUrl, wsUrl: target.wsUrl));
      if (_wanted && _broadcaster == broadcaster) {
        state = state.copyWith(status: RadioMicStatus.live, clearProblem: true);
      }
    } on Object catch (error) {
      await _dropped(input, error is StateError ? error.message : _describe(error));
    }
  }

  Future<void> _dropped(RadioInput input, String why) async {
    if (!_wanted) return;
    state = state.copyWith(status: RadioMicStatus.reconnecting, problem: why);
    await Future<void>.delayed(const Duration(seconds: 3));
    await _connect(input);
  }

  Future<void> endBroadcast() async {
    _wanted = false;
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
