// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministries_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ministriesRepository)
final ministriesRepositoryProvider = MinistriesRepositoryProvider._();

final class MinistriesRepositoryProvider
    extends
        $FunctionalProvider<
          MinistriesRepository,
          MinistriesRepository,
          MinistriesRepository
        >
    with $Provider<MinistriesRepository> {
  MinistriesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ministriesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ministriesRepositoryHash();

  @$internal
  @override
  $ProviderElement<MinistriesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MinistriesRepository create(Ref ref) {
    return ministriesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MinistriesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MinistriesRepository>(value),
    );
  }
}

String _$ministriesRepositoryHash() =>
    r'6c7fc0a1927c5fc071fb47796e7017b2f13c64d7';
