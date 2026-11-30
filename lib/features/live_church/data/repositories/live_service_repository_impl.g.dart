// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_service_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(liveServiceRepository)
final liveServiceRepositoryProvider = LiveServiceRepositoryProvider._();

final class LiveServiceRepositoryProvider
    extends $FunctionalProvider<LiveServiceRepository, LiveServiceRepository, LiveServiceRepository>
    with $Provider<LiveServiceRepository> {
  LiveServiceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveServiceRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveServiceRepositoryHash();

  @$internal
  @override
  $ProviderElement<LiveServiceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LiveServiceRepository create(Ref ref) {
    return liveServiceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveServiceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveServiceRepository>(value),
    );
  }
}

String _$liveServiceRepositoryHash() => r'4e9d50b13cdbeb574cbd9a999e5e1cf7f60f0e86';
