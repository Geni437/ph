// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(adminOverviewRepository)
final adminOverviewRepositoryProvider = AdminOverviewRepositoryProvider._();

final class AdminOverviewRepositoryProvider
    extends
        $FunctionalProvider<
          AdminOverviewRepository,
          AdminOverviewRepository,
          AdminOverviewRepository
        >
    with $Provider<AdminOverviewRepository> {
  AdminOverviewRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminOverviewRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminOverviewRepositoryHash();

  @$internal
  @override
  $ProviderElement<AdminOverviewRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AdminOverviewRepository create(Ref ref) {
    return adminOverviewRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AdminOverviewRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AdminOverviewRepository>(value),
    );
  }
}

String _$adminOverviewRepositoryHash() =>
    r'd7c4997c4815c104c70da1538e8bbe0297596e12';
