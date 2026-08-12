// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_stream_status_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(liveStreamStatus)
final liveStreamStatusProvider = LiveStreamStatusProvider._();

final class LiveStreamStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<LiveStreamStatus>,
          LiveStreamStatus,
          FutureOr<LiveStreamStatus>
        >
    with $FutureModifier<LiveStreamStatus>, $FutureProvider<LiveStreamStatus> {
  LiveStreamStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveStreamStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveStreamStatusHash();

  @$internal
  @override
  $FutureProviderElement<LiveStreamStatus> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LiveStreamStatus> create(Ref ref) {
    return liveStreamStatus(ref);
  }
}

String _$liveStreamStatusHash() => r'1b0d6c0997477d03eb92a923a9bfe0e75012e9e9';
