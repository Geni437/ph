// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_cache_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(localCacheStore)
final localCacheStoreProvider = LocalCacheStoreProvider._();

final class LocalCacheStoreProvider
    extends
        $FunctionalProvider<LocalCacheStore, LocalCacheStore, LocalCacheStore>
    with $Provider<LocalCacheStore> {
  LocalCacheStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localCacheStoreProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localCacheStoreHash();

  @$internal
  @override
  $ProviderElement<LocalCacheStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocalCacheStore create(Ref ref) {
    return localCacheStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalCacheStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalCacheStore>(value),
    );
  }
}

String _$localCacheStoreHash() => r'8738f96345cb160901552ec1e1cc33b419faceb8';
