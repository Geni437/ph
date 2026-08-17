// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(totalUserCount)
final totalUserCountProvider = TotalUserCountProvider._();

final class TotalUserCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  TotalUserCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalUserCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalUserCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return totalUserCount(ref);
  }
}

String _$totalUserCountHash() => r'3a9e06c71044e0bc1c61ff322eef602afa3d20cd';

/// Profiles created in the last 7 days.

@ProviderFor(newUserCount)
final newUserCountProvider = NewUserCountProvider._();

/// Profiles created in the last 7 days.

final class NewUserCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Profiles created in the last 7 days.
  NewUserCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'newUserCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$newUserCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return newUserCount(ref);
  }
}

String _$newUserCountHash() => r'730ac12334d22bef2d84f14b4cfd6c40b12158fd';

/// Pending membership requests across every ministry — see
/// `MinistriesRepository.getPendingMembershipCount`.

@ProviderFor(pendingMembershipCount)
final pendingMembershipCountProvider = PendingMembershipCountProvider._();

/// Pending membership requests across every ministry — see
/// `MinistriesRepository.getPendingMembershipCount`.

final class PendingMembershipCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Pending membership requests across every ministry — see
  /// `MinistriesRepository.getPendingMembershipCount`.
  PendingMembershipCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingMembershipCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingMembershipCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return pendingMembershipCount(ref);
  }
}

String _$pendingMembershipCountHash() =>
    r'6b2375c04e6dfa4520fac5256944becdfef6027b';
