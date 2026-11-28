import 'package:freezed_annotation/freezed_annotation.dart';

part 'tts_narration_state.freezed.dart';

enum TtsPlaybackStatus { idle, speaking, paused }

@freezed
sealed class TtsNarrationState with _$TtsNarrationState {
  const factory TtsNarrationState({
    @Default(TtsPlaybackStatus.idle) TtsPlaybackStatus status,
    @Default(<String>[]) List<String> segments,
    @Default(0) int currentSegmentIndex,
    @Default(1) double rate,
  }) = _TtsNarrationState;
}
