// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prophetic_seed_admin_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(propheticSeedAdminRepository)
final propheticSeedAdminRepositoryProvider =
    PropheticSeedAdminRepositoryProvider._();

final class PropheticSeedAdminRepositoryProvider
    extends
        $FunctionalProvider<
          PropheticSeedAdminRepository,
          PropheticSeedAdminRepository,
          PropheticSeedAdminRepository
        >
    with $Provider<PropheticSeedAdminRepository> {
  PropheticSeedAdminRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'propheticSeedAdminRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$propheticSeedAdminRepositoryHash();

  @$internal
  @override
  $ProviderElement<PropheticSeedAdminRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PropheticSeedAdminRepository create(Ref ref) {
    return propheticSeedAdminRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PropheticSeedAdminRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PropheticSeedAdminRepository>(value),
    );
  }
}

String _$propheticSeedAdminRepositoryHash() =>
    r'82f5ee0bcbd3a3252704ef19ee8f18d2811fd8aa';
