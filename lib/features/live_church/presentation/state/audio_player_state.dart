import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/sermon.dart';

part 'audio_player_state.freezed.dart';

@freezed
sealed class AudioPlayerState with _$AudioPlayerState {
  const factory AudioPlayerState({
    Sermon? sermon,
    @Default(false) bool isPlaying,
    @Default(false) bool isBuffering,
    @Default(Duration.zero) Duration position,
    Duration? duration,
    String? errorMessage,
  }) = _AudioPlayerState;
}

extension AudioPlayerStateX on AudioPlayerState {
  bool get hasActiveSermon => sermon != null;
}
