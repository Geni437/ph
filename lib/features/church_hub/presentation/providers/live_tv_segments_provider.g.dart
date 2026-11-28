// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_tv_segments_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Live segment first, then archived newest-first — shared by the admin
/// management screen and the member Watch Live screen's replay list.

@ProviderFor(liveTvSegments)
final liveTvSegmentsProvider = LiveTvSegmentsProvider._();

/// Live segment first, then archived newest-first — shared by the admin
/// management screen and the member Watch Live screen's replay list.

final class LiveTvSegmentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveTvSegment>>,
          List<LiveTvSegment>,
          FutureOr<List<LiveTvSegment>>
        >
    with
        $FutureModifier<List<LiveTvSegment>>,
        $FutureProvider<List<LiveTvSegment>> {
  /// Live segment first, then archived newest-first — shared by the admin
  /// management screen and the member Watch Live screen's replay list.
  LiveTvSegmentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveTvSegmentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveTvSegmentsHash();

  @$internal
  @override
  $FutureProviderElement<List<LiveTvSegment>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LiveTvSegment>> create(Ref ref) {
    return liveTvSegments(ref);
  }
}

String _$liveTvSegmentsHash() => r'3cc02dee8da970c5c2d2f3164ecd5e8c044a98de';
