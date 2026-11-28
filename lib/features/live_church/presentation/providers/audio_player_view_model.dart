import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/repositories/download_repository_impl.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/sermon.dart';
import '../state/audio_player_state.dart';

part 'audio_player_view_model.g.dart';

const Duration _progressSaveInterval = Duration(seconds: 15);

/// The single source of truth for "what's currently playing," so a
/// persistent mini-player can survive navigation. `keepAlive` for exactly
/// that reason. Checks local storage for a downloaded file before falling
/// back to streaming `audioUrl`, and periodically persists playback
/// position so "Continue Watching" reflects it.
@Riverpod(keepAlive: true)
class AudioPlayerViewModel extends _$AudioPlayerViewModel {
  late final AudioPlayer _player;
  Timer? _progressTimer;

  @override
  AudioPlayerState build() {
    _player = AudioPlayer();
    _player.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
    });
    _player.processingStateStream.listen((processingState) {
      state = state.copyWith(
        isBuffering:
            processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering,
      );
      if (processingState == ProcessingState.completed) {
        unawaited(_saveProgress());
      }
    });
    _player.positionStream.listen((position) {
      state = state.copyWith(position: position);
    });
    _player.durationStream.listen((duration) {
      state = state.copyWith(duration: duration);
    });
    ref.onDispose(() {
      _progressTimer?.cancel();
      unawaited(_player.dispose());
    });
    return const AudioPlayerState();
  }

  Future<void> play(Sermon sermon) async {
    if (state.sermon?.id == sermon.id) {
      await _player.play();
      return;
    }
    await _saveProgress();
    _progressTimer?.cancel();
    state = AudioPlayerState(sermon: sermon);

    final String? audioUrl = sermon.audioUrl;
    if (audioUrl == null || audioUrl.isEmpty) {
      state = state.copyWith(errorMessage: 'This sermon has no audio.');
      return;
    }

    try {
      final downloadRepository = ref.read(downloadRepositoryProvider);
      final localPath = await downloadRepository.getLocalPath(sermon.id);
      await _player.setAudioSource(
        localPath != null
            ? AudioSource.uri(Uri.file(localPath))
            : AudioSource.uri(Uri.parse(audioUrl)),
      );
      await _player.play();
      _progressTimer = Timer.periodic(
        _progressSaveInterval,
        (_) => _saveProgress(),
      );
      unawaited(ref.read(liveChurchRepositoryProvider).incrementViewCount(sermon.id));
    } on Object {
      state = state.copyWith(
        errorMessage: "Couldn't play this sermon. Check your connection.",
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await pause();
    } else {
      await _player.play();
    }
  }

  Future<void> pause() async {
    await _player.pause();
    await _saveProgress();
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> stop() async {
    await _saveProgress();
    _progressTimer?.cancel();
    await _player.stop();
    state = const AudioPlayerState();
  }

  Future<void> _saveProgress() async {
    final sermon = state.sermon;
    final userId = _currentUserId();
    if (sermon == null || userId == null) return;
    final repository = ref.read(liveChurchRepositoryProvider);
    await repository.savePlaybackProgress(
      userId: userId,
      sermonId: sermon.id,
      positionSeconds: state.position.inSeconds,
      durationSeconds: state.duration?.inSeconds,
    );
  }

  /// Best-effort, non-throwing — a failed progress save should never crash
  /// playback, unlike `currentUserIdProvider`'s hard requirement for reads.
  String? _currentUserId() {
    final status = ref.read(authStateChangesProvider).value;
    return switch (status) {
      AuthStatusAuthenticated(:final user) => user.id,
      _ => null,
    };
  }
}
