// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_call_participants_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Host/admin-only in practice, enforced by RLS. Family-keyed by
/// `groupCallId`. The admin participant-management screen filters
/// pending/approved into two sections client-side, same convention as
/// `ministryMembersProvider`.

@ProviderFor(groupCallParticipants)
final groupCallParticipantsProvider = GroupCallParticipantsFamily._();

/// Host/admin-only in practice, enforced by RLS. Family-keyed by
/// `groupCallId`. The admin participant-management screen filters
/// pending/approved into two sections client-side, same convention as
/// `ministryMembersProvider`.

final class GroupCallParticipantsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GroupCallParticipant>>,
          List<GroupCallParticipant>,
          FutureOr<List<GroupCallParticipant>>
        >
    with
        $FutureModifier<List<GroupCallParticipant>>,
        $FutureProvider<List<GroupCallParticipant>> {
  /// Host/admin-only in practice, enforced by RLS. Family-keyed by
  /// `groupCallId`. The admin participant-management screen filters
  /// pending/approved into two sections client-side, same convention as
  /// `ministryMembersProvider`.
  GroupCallParticipantsProvider._({
    required GroupCallParticipantsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupCallParticipantsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupCallParticipantsHash();

  @override
  String toString() {
    return r'groupCallParticipantsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<GroupCallParticipant>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GroupCallParticipant>> create(Ref ref) {
    final argument = this.argument as String;
    return groupCallParticipants(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupCallParticipantsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupCallParticipantsHash() =>
    r'b9a60bb3c0e596a96b5cb6c1791ee7a96d5cefc9';

/// Host/admin-only in practice, enforced by RLS. Family-keyed by
/// `groupCallId`. The admin participant-management screen filters
/// pending/approved into two sections client-side, same convention as
/// `ministryMembersProvider`.

final class GroupCallParticipantsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<GroupCallParticipant>>,
          String
        > {
  GroupCallParticipantsFamily._()
    : super(
        retry: null,
        name: r'groupCallParticipantsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Host/admin-only in practice, enforced by RLS. Family-keyed by
  /// `groupCallId`. The admin participant-management screen filters
  /// pending/approved into two sections client-side, same convention as
  /// `ministryMembersProvider`.

  GroupCallParticipantsProvider call(String groupCallId) =>
      GroupCallParticipantsProvider._(argument: groupCallId, from: this);

  @override
  String toString() => r'groupCallParticipantsProvider';
}
