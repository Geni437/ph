// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_group_call_participant_count_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Count of pending join requests across every group session — used by
/// `VideoCallsQueueRow`'s combined badge, same reasoning
/// `getPendingMembershipCount` uses for ministries.

@ProviderFor(pendingGroupCallParticipantCount)
final pendingGroupCallParticipantCountProvider =
    PendingGroupCallParticipantCountProvider._();

/// Count of pending join requests across every group session — used by
/// `VideoCallsQueueRow`'s combined badge, same reasoning
/// `getPendingMembershipCount` uses for ministries.

final class PendingGroupCallParticipantCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Count of pending join requests across every group session — used by
  /// `VideoCallsQueueRow`'s combined badge, same reasoning
  /// `getPendingMembershipCount` uses for ministries.
  PendingGroupCallParticipantCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingGroupCallParticipantCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingGroupCallParticipantCountHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return pendingGroupCallParticipantCount(ref);
  }
}

String _$pendingGroupCallParticipantCountHash() =>
    r'2656834353a2099e45717563aa450112780bca65';
