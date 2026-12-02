import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../live_church/presentation/providers/audio_player_view_model.dart';

class RadioPlayerState {
  const RadioPlayerState({
    this.url,
    this.playing = false,
    this.buffering = false,
    this.problem,
  });

  /// The station's HLS address while the radio is loaded (playing or paused).
  final String? url;
  final bool playing;
  final bool buffering;

  /// Why it stopped (lost connection, station off air).
  final String? problem;

  bool get active => url != null;
}

/// Listening to the 24/7 radio. A player of its own, kept alive for the mini
/// bar, and never at the same time as a sermon: starting one pauses the
/// other. Always joins at the live edge, so a pause means "mute until I'm
/// back", not "catch up later".
class RadioPlayerController extends Notifier<RadioPlayerState> {
  late final AudioPlayer _player;

  @override
  RadioPlayerState build() {
    _player = AudioPlayer();
    final subscriptions = [
      _player.playerStateStream.listen((s) {
        state = RadioPlayerState(
          url: state.url,
          playing: s.playing,
          buffering:
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering,
          problem: state.problem,
        );
      }),
      _player.playbackEventStream.listen(
        (_) {},
        onError: (Object _) {
          state = RadioPlayerState(
            url: state.url,
            problem: 'The radio stream dropped. Tap play to reconnect.',
          );
        },
      ),
    ];
    // A sermon starting stops the radio.
    ref.listen(audioPlayerViewModelProvider.select((s) => s.isPlaying), (
      _,
      sermonPlaying,
    ) {
      if (sermonPlaying && state.playing) unawaited(_player.pause());
    });
    ref.onDispose(() {
      for (final s in subscriptions) {
        unawaited(s.cancel());
      }
      unawaited(_player.dispose());
    });
    return const RadioPlayerState();
  }

  Future<void> listen(String url) async {
    await ref.read(audioPlayerViewModelProvider.notifier).pause();
    state = RadioPlayerState(url: url, buffering: true);
    try {
      // Reloaded every time: a live stream resumed from a pause would play
      // stale audio, and the HLS playlist may have moved on.
      await _player.setAudioSource(HlsAudioSource(Uri.parse(url)));
      unawaited(_player.play());
    } on Object {
      state = RadioPlayerState(
        url: url,
        problem:
            "Couldn't connect to the radio. Check your connection and try again.",
      );
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> stop() async {
    await _player.stop();
    state = const RadioPlayerState();
  }
}

final NotifierProvider<RadioPlayerController, RadioPlayerState>
radioPlayerControllerProvider =
    NotifierProvider<RadioPlayerController, RadioPlayerState>(
      RadioPlayerController.new,
    );
