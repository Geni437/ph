// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'membership_decision_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A leader's approve/decline/remove action on one request/member.
/// Family-keyed by `(ministryId, userId)` — a members list must let one
/// row's action show a loading state without freezing every other
/// row's actions too, the same reasoning `RsvpViewModel`/
/// `RecurringGiftCancelViewModel` used.

@ProviderFor(MembershipDecisionViewModel)
final membershipDecisionViewModelProvider =
    MembershipDecisionViewModelFamily._();

/// A leader's approve/decline/remove action on one request/member.
/// Family-keyed by `(ministryId, userId)` — a members list must let one
/// row's action show a loading state without freezing every other
/// row's actions too, the same reasoning `RsvpViewModel`/
/// `RecurringGiftCancelViewModel` used.
final class MembershipDecisionViewModelProvider
    extends $NotifierProvider<MembershipDecisionViewModel, AsyncValue<void>> {
  /// A leader's approve/decline/remove action on one request/member.
  /// Family-keyed by `(ministryId, userId)` — a members list must let one
  /// row's action show a loading state without freezing every other
  /// row's actions too, the same reasoning `RsvpViewModel`/
  /// `RecurringGiftCancelViewModel` used.
  MembershipDecisionViewModelProvider._({
    required MembershipDecisionViewModelFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'membershipDecisionViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$membershipDecisionViewModelHash();

  @override
  String toString() {
    return r'membershipDecisionViewModelProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  MembershipDecisionViewModel create() => MembershipDecisionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MembershipDecisionViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$membershipDecisionViewModelHash() =>
    r'9de1bb34cccd6f243f28c286344eac6bf1411905';

/// A leader's approve/decline/remove action on one request/member.
/// Family-keyed by `(ministryId, userId)` — a members list must let one
/// row's action show a loading state without freezing every other
/// row's actions too, the same reasoning `RsvpViewModel`/
/// `RecurringGiftCancelViewModel` used.

final class MembershipDecisionViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          MembershipDecisionViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          (String, String)
        > {
  MembershipDecisionViewModelFamily._()
    : super(
        retry: null,
        name: r'membershipDecisionViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A leader's approve/decline/remove action on one request/member.
  /// Family-keyed by `(ministryId, userId)` — a members list must let one
  /// row's action show a loading state without freezing every other
  /// row's actions too, the same reasoning `RsvpViewModel`/
  /// `RecurringGiftCancelViewModel` used.

  MembershipDecisionViewModelProvider call(String ministryId, String userId) =>
      MembershipDecisionViewModelProvider._(
        argument: (ministryId, userId),
        from: this,
      );

  @override
  String toString() => r'membershipDecisionViewModelProvider';
}

/// A leader's approve/decline/remove action on one request/member.
/// Family-keyed by `(ministryId, userId)` — a members list must let one
/// row's action show a loading state without freezing every other
/// row's actions too, the same reasoning `RsvpViewModel`/
/// `RecurringGiftCancelViewModel` used.

abstract class _$MembershipDecisionViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as (String, String);
  String get ministryId => _$args.$1;
  String get userId => _$args.$2;

  AsyncValue<void> build(String ministryId, String userId);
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
