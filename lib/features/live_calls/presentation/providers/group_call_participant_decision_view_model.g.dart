// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_call_participant_decision_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin's approve/decline action on one pending participant.
/// Family-keyed by `(groupCallId, userId)`, same reasoning as
/// `MembershipDecisionViewModel`.

@ProviderFor(GroupCallParticipantDecisionViewModel)
final groupCallParticipantDecisionViewModelProvider =
    GroupCallParticipantDecisionViewModelFamily._();

/// An admin's approve/decline action on one pending participant.
/// Family-keyed by `(groupCallId, userId)`, same reasoning as
/// `MembershipDecisionViewModel`.
final class GroupCallParticipantDecisionViewModelProvider
    extends
        $NotifierProvider<
          GroupCallParticipantDecisionViewModel,
          AsyncValue<void>
        > {
  /// An admin's approve/decline action on one pending participant.
  /// Family-keyed by `(groupCallId, userId)`, same reasoning as
  /// `MembershipDecisionViewModel`.
  GroupCallParticipantDecisionViewModelProvider._({
    required GroupCallParticipantDecisionViewModelFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'groupCallParticipantDecisionViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() =>
      _$groupCallParticipantDecisionViewModelHash();

  @override
  String toString() {
    return r'groupCallParticipantDecisionViewModelProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  GroupCallParticipantDecisionViewModel create() =>
      GroupCallParticipantDecisionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GroupCallParticipantDecisionViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupCallParticipantDecisionViewModelHash() =>
    r'32c8a4293004405d99f4fca31d597900034238b5';

/// An admin's approve/decline action on one pending participant.
/// Family-keyed by `(groupCallId, userId)`, same reasoning as
/// `MembershipDecisionViewModel`.

final class GroupCallParticipantDecisionViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          GroupCallParticipantDecisionViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          (String, String)
        > {
  GroupCallParticipantDecisionViewModelFamily._()
    : super(
        retry: null,
        name: r'groupCallParticipantDecisionViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin's approve/decline action on one pending participant.
  /// Family-keyed by `(groupCallId, userId)`, same reasoning as
  /// `MembershipDecisionViewModel`.

  GroupCallParticipantDecisionViewModelProvider call(
    String groupCallId,
    String userId,
  ) => GroupCallParticipantDecisionViewModelProvider._(
    argument: (groupCallId, userId),
    from: this,
  );

  @override
  String toString() => r'groupCallParticipantDecisionViewModelProvider';
}

/// An admin's approve/decline action on one pending participant.
/// Family-keyed by `(groupCallId, userId)`, same reasoning as
/// `MembershipDecisionViewModel`.

abstract class _$GroupCallParticipantDecisionViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as (String, String);
  String get groupCallId => _$args.$1;
  String get userId => _$args.$2;

  AsyncValue<void> build(String groupCallId, String userId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
