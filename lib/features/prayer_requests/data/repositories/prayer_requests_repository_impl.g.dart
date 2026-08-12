// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_requests_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(prayerRequestsRepository)
final prayerRequestsRepositoryProvider = PrayerRequestsRepositoryProvider._();

final class PrayerRequestsRepositoryProvider
    extends
        $FunctionalProvider<
          PrayerRequestsRepository,
          PrayerRequestsRepository,
          PrayerRequestsRepository
        >
    with $Provider<PrayerRequestsRepository> {
  PrayerRequestsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerRequestsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerRequestsRepositoryHash();

  @$internal
  @override
  $ProviderElement<PrayerRequestsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PrayerRequestsRepository create(Ref ref) {
    return prayerRequestsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrayerRequestsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PrayerRequestsRepository>(value),
    );
  }
}

String _$prayerRequestsRepositoryHash() =>
    r'7d79f2c52d57928038c074484c6967ebe5c7ec18';
