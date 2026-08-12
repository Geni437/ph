// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Newest-updated first. Both the "History" tab and the "Continue
/// Watching" row are derived views over this single fetch — see
/// [continueWatching] — rather than two separate queries.

@ProviderFor(playbackHistory)
final playbackHistoryProvider = PlaybackHistoryProvider._();

/// Newest-updated first. Both the "History" tab and the "Continue
/// Watching" row are derived views over this single fetch — see
/// [continueWatching] — rather than two separate queries.

final class PlaybackHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SermonProgress>>,
          List<SermonProgress>,
          FutureOr<List<SermonProgress>>
        >
    with
        $FutureModifier<List<SermonProgress>>,
        $FutureProvider<List<SermonProgress>> {
  /// Newest-updated first. Both the "History" tab and the "Continue
  /// Watching" row are derived views over this single fetch — see
  /// [continueWatching] — rather than two separate queries.
  PlaybackHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackHistoryHash();

  @$internal
  @override
  $FutureProviderElement<List<SermonProgress>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SermonProgress>> create(Ref ref) {
    return playbackHistory(ref);
  }
}

String _$playbackHistoryHash() => r'ab86180017ea84f89233ad1244471a885c6a4277';

/// The subset of [playbackHistory] that isn't finished yet, for the
/// dashboard's "Continue Watching" row.

@ProviderFor(continueWatching)
final continueWatchingProvider = ContinueWatchingProvider._();

/// The subset of [playbackHistory] that isn't finished yet, for the
/// dashboard's "Continue Watching" row.

final class ContinueWatchingProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SermonProgress>>,
          List<SermonProgress>,
          FutureOr<List<SermonProgress>>
        >
    with
        $FutureModifier<List<SermonProgress>>,
        $FutureProvider<List<SermonProgress>> {
  /// The subset of [playbackHistory] that isn't finished yet, for the
  /// dashboard's "Continue Watching" row.
  ContinueWatchingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'continueWatchingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$continueWatchingHash();

  @$internal
  @override
  $FutureProviderElement<List<SermonProgress>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SermonProgress>> create(Ref ref) {
    return continueWatching(ref);
  }
}

String _$continueWatchingHash() => r'4a7e24d0473e44734e95ff39f4f985c7d0e99cae';
