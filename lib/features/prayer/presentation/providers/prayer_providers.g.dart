// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in member's requests, newest first; empty when signed out.

@ProviderFor(myPrayerRequests)
final myPrayerRequestsProvider = MyPrayerRequestsProvider._();

/// The signed-in member's requests, newest first; empty when signed out.

final class MyPrayerRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PrayerRequest>>,
          List<PrayerRequest>,
          FutureOr<List<PrayerRequest>>
        >
    with
        $FutureModifier<List<PrayerRequest>>,
        $FutureProvider<List<PrayerRequest>> {
  /// The signed-in member's requests, newest first; empty when signed out.
  MyPrayerRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myPrayerRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myPrayerRequestsHash();

  @$internal
  @override
  $FutureProviderElement<List<PrayerRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PrayerRequest>> create(Ref ref) {
    return myPrayerRequests(ref);
  }
}

String _$myPrayerRequestsHash() => r'58a0e0befe3bfdb16d0310e250531b3f86cb9567';

/// Every request with who asked — the admin Prayer page.

@ProviderFor(adminPrayerRequests)
final adminPrayerRequestsProvider = AdminPrayerRequestsProvider._();

/// Every request with who asked — the admin Prayer page.

final class AdminPrayerRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminPrayerRequest>>,
          List<AdminPrayerRequest>,
          FutureOr<List<AdminPrayerRequest>>
        >
    with
        $FutureModifier<List<AdminPrayerRequest>>,
        $FutureProvider<List<AdminPrayerRequest>> {
  /// Every request with who asked — the admin Prayer page.
  AdminPrayerRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminPrayerRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminPrayerRequestsHash();

  @$internal
  @override
  $FutureProviderElement<List<AdminPrayerRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminPrayerRequest>> create(Ref ref) {
    return adminPrayerRequests(ref);
  }
}

String _$adminPrayerRequestsHash() =>
    r'ce983644000bacbdacdb128667921398788439d4';

/// The community prayer wall: newest first, more pages on demand, and
/// "I prayed" applied straight away (undone if saving fails).

@ProviderFor(PrayerWall)
final prayerWallProvider = PrayerWallProvider._();

/// The community prayer wall: newest first, more pages on demand, and
/// "I prayed" applied straight away (undone if saving fails).
final class PrayerWallProvider
    extends $AsyncNotifierProvider<PrayerWall, List<PrayerWallPost>> {
  /// The community prayer wall: newest first, more pages on demand, and
  /// "I prayed" applied straight away (undone if saving fails).
  PrayerWallProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerWallProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerWallHash();

  @$internal
  @override
  PrayerWall create() => PrayerWall();
}

String _$prayerWallHash() => r'b982c50b38452f4e108f89f7cf1ace627a2321de';

/// The community prayer wall: newest first, more pages on demand, and
/// "I prayed" applied straight away (undone if saving fails).

abstract class _$PrayerWall extends $AsyncNotifier<List<PrayerWallPost>> {
  FutureOr<List<PrayerWallPost>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<PrayerWallPost>>, List<PrayerWallPost>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<PrayerWallPost>>,
                List<PrayerWallPost>
              >,
              AsyncValue<List<PrayerWallPost>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
