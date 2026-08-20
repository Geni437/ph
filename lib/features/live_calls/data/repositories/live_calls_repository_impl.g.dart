// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_calls_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(liveCallsRepository)
final liveCallsRepositoryProvider = LiveCallsRepositoryProvider._();

final class LiveCallsRepositoryProvider
    extends
        $FunctionalProvider<
          LiveCallsRepository,
          LiveCallsRepository,
          LiveCallsRepository
        >
    with $Provider<LiveCallsRepository> {
  LiveCallsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveCallsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveCallsRepositoryHash();

  @$internal
  @override
  $ProviderElement<LiveCallsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LiveCallsRepository create(Ref ref) {
    return liveCallsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveCallsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveCallsRepository>(value),
    );
  }
}

String _$liveCallsRepositoryHash() =>
    r'044cda9f78ab76fe7139c5c5f7fc78e4a6bb3b31';
