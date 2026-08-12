// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_player_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single source of truth for "what's currently playing," so a
/// persistent mini-player can survive navigation. `keepAlive` for exactly
/// that reason. Checks local storage for a downloaded file before falling
/// back to streaming `audioUrl`, and periodically persists playback
/// position so "Continue Watching" reflects it.

@ProviderFor(AudioPlayerViewModel)
final audioPlayerViewModelProvider = AudioPlayerViewModelProvider._();

/// The single source of truth for "what's currently playing," so a
/// persistent mini-player can survive navigation. `keepAlive` for exactly
/// that reason. Checks local storage for a downloaded file before falling
/// back to streaming `audioUrl`, and periodically persists playback
/// position so "Continue Watching" reflects it.
final class AudioPlayerViewModelProvider
    extends $NotifierProvider<AudioPlayerViewModel, AudioPlayerState> {
  /// The single source of truth for "what's currently playing," so a
  /// persistent mini-player can survive navigation. `keepAlive` for exactly
  /// that reason. Checks local storage for a downloaded file before falling
  /// back to streaming `audioUrl`, and periodically persists playback
  /// position so "Continue Watching" reflects it.
  AudioPlayerViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioPlayerViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioPlayerViewModelHash();

  @$internal
  @override
  AudioPlayerViewModel create() => AudioPlayerViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioPlayerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioPlayerState>(value),
    );
  }
}

String _$audioPlayerViewModelHash() =>
    r'f0605a4d88f81b97cd47c257733ff69bbc13bdf5';

/// The single source of truth for "what's currently playing," so a
/// persistent mini-player can survive navigation. `keepAlive` for exactly
/// that reason. Checks local storage for a downloaded file before falling
/// back to streaming `audioUrl`, and periodically persists playback
/// position so "Continue Watching" reflects it.

abstract class _$AudioPlayerViewModel extends $Notifier<AudioPlayerState> {
  AudioPlayerState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AudioPlayerState, AudioPlayerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AudioPlayerState, AudioPlayerState>,
              AudioPlayerState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
