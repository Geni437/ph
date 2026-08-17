// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_catalog_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminCatalogRepository)
final adminCatalogRepositoryProvider = AdminCatalogRepositoryProvider._();

final class AdminCatalogRepositoryProvider
    extends
        $FunctionalProvider<
          AdminCatalogRepository,
          AdminCatalogRepository,
          AdminCatalogRepository
        >
    with $Provider<AdminCatalogRepository> {
  AdminCatalogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminCatalogRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminCatalogRepositoryHash();

  @$internal
  @override
  $ProviderElement<AdminCatalogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AdminCatalogRepository create(Ref ref) {
    return adminCatalogRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminCatalogRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminCatalogRepository>(value),
    );
  }
}

String _$adminCatalogRepositoryHash() =>
    r'46b1b461ce736009382b326cc2e34a5361d7e99a';
