// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_church_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(liveChurchRepository)
final liveChurchRepositoryProvider = LiveChurchRepositoryProvider._();

final class LiveChurchRepositoryProvider
    extends
        $FunctionalProvider<
          LiveChurchRepository,
          LiveChurchRepository,
          LiveChurchRepository
        >
    with $Provider<LiveChurchRepository> {
  LiveChurchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveChurchRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveChurchRepositoryHash();

  @$internal
  @override
  $ProviderElement<LiveChurchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LiveChurchRepository create(Ref ref) {
    return liveChurchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveChurchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveChurchRepository>(value),
    );
  }
}

String _$liveChurchRepositoryHash() =>
    r'49209b21070e5316e883bae39e7f144e3ecd09cc';
