// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'giving_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(givingRepository)
final givingRepositoryProvider = GivingRepositoryProvider._();

final class GivingRepositoryProvider
    extends
        $FunctionalProvider<
          GivingRepository,
          GivingRepository,
          GivingRepository
        >
    with $Provider<GivingRepository> {
  GivingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'givingRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$givingRepositoryHash();

  @$internal
  @override
  $ProviderElement<GivingRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GivingRepository create(Ref ref) {
    return givingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GivingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GivingRepository>(value),
    );
  }
}

String _$givingRepositoryHash() => r'31a258fa6eb8092737e7ebb21ce4c2902f249058';
