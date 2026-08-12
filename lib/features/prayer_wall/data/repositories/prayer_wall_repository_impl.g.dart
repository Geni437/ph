// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_wall_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(prayerWallRepository)
final prayerWallRepositoryProvider = PrayerWallRepositoryProvider._();

final class PrayerWallRepositoryProvider
    extends
        $FunctionalProvider<
          PrayerWallRepository,
          PrayerWallRepository,
          PrayerWallRepository
        >
    with $Provider<PrayerWallRepository> {
  PrayerWallRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerWallRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerWallRepositoryHash();

  @$internal
  @override
  $ProviderElement<PrayerWallRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PrayerWallRepository create(Ref ref) {
    return prayerWallRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrayerWallRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrayerWallRepository>(value),
    );
  }
}

String _$prayerWallRepositoryHash() =>
    r'538198388d6136a5a71788f63bf1c1a02e401d1b';
