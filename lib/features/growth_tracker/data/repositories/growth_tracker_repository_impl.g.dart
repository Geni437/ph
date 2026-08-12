// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'growth_tracker_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(growthTrackerRepository)
final growthTrackerRepositoryProvider = GrowthTrackerRepositoryProvider._();

final class GrowthTrackerRepositoryProvider
    extends
        $FunctionalProvider<
          GrowthTrackerRepository,
          GrowthTrackerRepository,
          GrowthTrackerRepository
        >
    with $Provider<GrowthTrackerRepository> {
  GrowthTrackerRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'growthTrackerRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$growthTrackerRepositoryHash();

  @$internal
  @override
  $ProviderElement<GrowthTrackerRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GrowthTrackerRepository create(Ref ref) {
    return growthTrackerRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GrowthTrackerRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GrowthTrackerRepository>(value),
    );
  }
}

String _$growthTrackerRepositoryHash() =>
    r'5cd952452a222d9de140b08e8a50d2571732b168';
