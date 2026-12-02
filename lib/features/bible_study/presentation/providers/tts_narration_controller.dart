import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/flutter_tts_engine.dart';
import '../../domain/entities/tts_engine.dart';
import 'tts_narration_state.dart';

/// Swappable so tests can override with a fake [TtsEngine] — same DI
/// seam this codebase already uses for repositories.
final ttsEngineProvider = Provider<TtsEngine>((ref) => FlutterTtsEngine());

/// Reads scripture/devotional text aloud, one segment (verse or
/// paragraph) at a time, advancing automatically as each finishes.
/// Deliberately **not** a `@riverpod`/`Future`+`Result` provider —
/// `flutter_tts` is callback-driven, the same reasoning
/// `CallSessionController` documents for Agora.
///
/// `flutter_tts`'s pause/resume support is inconsistent across
/// platforms, so [pause] simply stops mid-segment and [resume] re-speaks
/// the current segment from its start rather than mid-sentence — a
/// deliberate simplification, not a bug.
class TtsNarrationController extends Notifier<TtsNarrationState> {
  TtsEngine get _engine => ref.read(ttsEngineProvider);

  @override
  TtsNarrationState build() {
    final TtsEngine engine = _engine
      ..setOnComplete(_handleComplete)
      ..setOnError(_handleError);
    // `ref.read` isn't allowed inside an onDispose callback, so the
    // engine is captured above rather than re-read via `_engine` here.
    ref.onDispose(() => unawaited(engine.stop()));
    return const TtsNarrationState();
  }

  /// Starts (or restarts) narration over a fresh list of segments — one
  /// per verse for Scripture, one per paragraph for a devotional.
  void start(List<String> segments) {
    if (segments.isEmpty) return;
    state = TtsNarrationState(
      status: TtsPlaybackStatus.speaking,
      segments: segments,
      rate: state.rate,
    );
    _speakCurrent();
  }

  void _speakCurrent() {
    if (state.currentSegmentIndex >= state.segments.length) {
      state = state.copyWith(status: TtsPlaybackStatus.idle);
      return;
    }
    unawaited(_engine.speak(state.segments[state.currentSegmentIndex]));
  }

  void _handleComplete() {
    // A stop()-triggered "completion" can still fire on some platforms
    // after pause/stop already changed state — ignore it then.
    if (state.status != TtsPlaybackStatus.speaking) return;
    final int next = state.currentSegmentIndex + 1;
    if (next >= state.segments.length) {
      state = state.copyWith(status: TtsPlaybackStatus.idle, currentSegmentIndex: 0);
      return;
    }
    state = state.copyWith(currentSegmentIndex: next);
    _speakCurrent();
  }

  void _handleError(String message) {
    state = state.copyWith(status: TtsPlaybackStatus.idle);
  }

  Future<void> pause() async {
    if (state.status != TtsPlaybackStatus.speaking) return;
    await _engine.stop();
    state = state.copyWith(status: TtsPlaybackStatus.paused);
  }

  void resume() {
    if (state.status != TtsPlaybackStatus.paused) return;
    state = state.copyWith(status: TtsPlaybackStatus.speaking);
    _speakCurrent();
  }

  Future<void> stop() async {
    await _engine.stop();
    // Keeps the member's chosen speed.
    state = TtsNarrationState(rate: state.rate);
  }

  Future<void> setRate(double rate) async {
    state = state.copyWith(rate: rate);
    await _engine.setSpeechRate(rate);
  }
}

/// Auto-disposed: reading aloud stops once no screen shows its controls.
final NotifierProvider<TtsNarrationController, TtsNarrationState>
    ttsNarrationControllerProvider =
    NotifierProvider.autoDispose<TtsNarrationController, TtsNarrationState>(
      TtsNarrationController.new,
    );
