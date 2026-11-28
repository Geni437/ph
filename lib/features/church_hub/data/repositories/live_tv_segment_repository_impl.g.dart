// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_tv_segment_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(liveTvSegmentRepository)
final liveTvSegmentRepositoryProvider = LiveTvSegmentRepositoryProvider._();

final class LiveTvSegmentRepositoryProvider
    extends
        $FunctionalProvider<
          LiveTvSegmentRepository,
          LiveTvSegmentRepository,
          LiveTvSegmentRepository
        >
    with $Provider<LiveTvSegmentRepository> {
  LiveTvSegmentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveTvSegmentRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveTvSegmentRepositoryHash();

  @$internal
  @override
  $ProviderElement<LiveTvSegmentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LiveTvSegmentRepository create(Ref ref) {
    return liveTvSegmentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveTvSegmentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveTvSegmentRepository>(value),
    );
  }
}

String _$liveTvSegmentRepositoryHash() =>
    r'7677f8b0f57424e8b8adfb710c2fe58e652e42fc';
