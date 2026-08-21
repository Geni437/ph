// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_call_requests_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every 1-on-1 request, every status — admin-only in practice (enforced
/// by RLS, not a client-side check). The admin dashboard partitions by
/// [CallRequestX.stage] client-side, same fetch-all convention
/// `ministryMembers`/`PrayerRequestsQueueRow` use.

@ProviderFor(adminCallRequests)
final adminCallRequestsProvider = AdminCallRequestsProvider._();

/// Every 1-on-1 request, every status — admin-only in practice (enforced
/// by RLS, not a client-side check). The admin dashboard partitions by
/// [CallRequestX.stage] client-side, same fetch-all convention
/// `ministryMembers`/`PrayerRequestsQueueRow` use.

final class AdminCallRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CallRequest>>,
          List<CallRequest>,
          FutureOr<List<CallRequest>>
        >
    with
        $FutureModifier<List<CallRequest>>,
        $FutureProvider<List<CallRequest>> {
  /// Every 1-on-1 request, every status — admin-only in practice (enforced
  /// by RLS, not a client-side check). The admin dashboard partitions by
  /// [CallRequestX.stage] client-side, same fetch-all convention
  /// `ministryMembers`/`PrayerRequestsQueueRow` use.
  AdminCallRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminCallRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminCallRequestsHash();

  @$internal
  @override
  $FutureProviderElement<List<CallRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CallRequest>> create(Ref ref) {
    return adminCallRequests(ref);
  }
}

String _$adminCallRequestsHash() => r'7cdd31761750c751f0f4e89dcc0039e2516652c9';
