// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_live_stream_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every service time regardless of active state — unlike
/// `getServiceTimes()`, which only returns active ones for the member
/// dashboard.

@ProviderFor(adminServiceTimes)
final adminServiceTimesProvider = AdminServiceTimesProvider._();

/// Every service time regardless of active state — unlike
/// `getServiceTimes()`, which only returns active ones for the member
/// dashboard.

final class AdminServiceTimesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ServiceTime>>,
          List<ServiceTime>,
          FutureOr<List<ServiceTime>>
        >
    with
        $FutureModifier<List<ServiceTime>>,
        $FutureProvider<List<ServiceTime>> {
  /// Every service time regardless of active state — unlike
  /// `getServiceTimes()`, which only returns active ones for the member
  /// dashboard.
  AdminServiceTimesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminServiceTimesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminServiceTimesHash();

  @$internal
  @override
  $FutureProviderElement<List<ServiceTime>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ServiceTime>> create(Ref ref) {
    return adminServiceTimes(ref);
  }
}

String _$adminServiceTimesHash() => r'25a7b50e48005ee7c930093c45cfad0524f568fc';
