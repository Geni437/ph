// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_group_participation_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Null if the signed-in user has never requested/joined this session (or
/// has since left) — same "null means no row" shape as
/// `getMyMembership`/`MinistryMembership?`. Family-keyed by `(groupCallId,
/// userId)`.

@ProviderFor(myGroupParticipation)
final myGroupParticipationProvider = MyGroupParticipationFamily._();

/// Null if the signed-in user has never requested/joined this session (or
/// has since left) — same "null means no row" shape as
/// `getMyMembership`/`MinistryMembership?`. Family-keyed by `(groupCallId,
/// userId)`.

final class MyGroupParticipationProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupCallParticipant?>,
          GroupCallParticipant?,
          FutureOr<GroupCallParticipant?>
        >
    with
        $FutureModifier<GroupCallParticipant?>,
        $FutureProvider<GroupCallParticipant?> {
  /// Null if the signed-in user has never requested/joined this session (or
  /// has since left) — same "null means no row" shape as
  /// `getMyMembership`/`MinistryMembership?`. Family-keyed by `(groupCallId,
  /// userId)`.
  MyGroupParticipationProvider._({
    required MyGroupParticipationFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'myGroupParticipationProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myGroupParticipationHash();

  @override
  String toString() {
    return r'myGroupParticipationProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<GroupCallParticipant?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<GroupCallParticipant?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return myGroupParticipation(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MyGroupParticipationProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myGroupParticipationHash() =>
    r'edfb685458b26d668d501342bf58c77090a0d963';

/// Null if the signed-in user has never requested/joined this session (or
/// has since left) — same "null means no row" shape as
/// `getMyMembership`/`MinistryMembership?`. Family-keyed by `(groupCallId,
/// userId)`.

final class MyGroupParticipationFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<GroupCallParticipant?>,
          (String, String)
        > {
  MyGroupParticipationFamily._()
    : super(
        retry: null,
        name: r'myGroupParticipationProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Null if the signed-in user has never requested/joined this session (or
  /// has since left) — same "null means no row" shape as
  /// `getMyMembership`/`MinistryMembership?`. Family-keyed by `(groupCallId,
  /// userId)`.

  MyGroupParticipationProvider call(String groupCallId, String userId) =>
      MyGroupParticipationProvider._(
        argument: (groupCallId, userId),
        from: this,
      );

  @override
  String toString() => r'myGroupParticipationProvider';
}
