// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'membership_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by `ministryId` — a list of ministry cards must let one
/// card's membership button show a loading state without freezing every
/// other card's button too, the same reasoning `RsvpViewModel` used in
/// Phase 5.

@ProviderFor(MembershipViewModel)
final membershipViewModelProvider = MembershipViewModelFamily._();

/// Family-keyed by `ministryId` — a list of ministry cards must let one
/// card's membership button show a loading state without freezing every
/// other card's button too, the same reasoning `RsvpViewModel` used in
/// Phase 5.
final class MembershipViewModelProvider
    extends $NotifierProvider<MembershipViewModel, AsyncValue<void>> {
  /// Family-keyed by `ministryId` — a list of ministry cards must let one
  /// card's membership button show a loading state without freezing every
  /// other card's button too, the same reasoning `RsvpViewModel` used in
  /// Phase 5.
  MembershipViewModelProvider._({
    required MembershipViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'membershipViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$membershipViewModelHash();

  @override
  String toString() {
    return r'membershipViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  MembershipViewModel create() => MembershipViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MembershipViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$membershipViewModelHash() =>
    r'd4721d8a4d699e17312226832b03eebf8adc3c10';

/// Family-keyed by `ministryId` — a list of ministry cards must let one
/// card's membership button show a loading state without freezing every
/// other card's button too, the same reasoning `RsvpViewModel` used in
/// Phase 5.

final class MembershipViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          MembershipViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  MembershipViewModelFamily._()
    : super(
        retry: null,
        name: r'membershipViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by `ministryId` — a list of ministry cards must let one
  /// card's membership button show a loading state without freezing every
  /// other card's button too, the same reasoning `RsvpViewModel` used in
  /// Phase 5.

  MembershipViewModelProvider call(String ministryId) =>
      MembershipViewModelProvider._(argument: ministryId, from: this);

  @override
  String toString() => r'membershipViewModelProvider';
}

/// Family-keyed by `ministryId` — a list of ministry cards must let one
/// card's membership button show a loading state without freezing every
/// other card's button too, the same reasoning `RsvpViewModel` used in
/// Phase 5.

abstract class _$MembershipViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get ministryId => _$args;

  AsyncValue<void> build(String ministryId);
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
    element.handleCreate(ref, () => build(_$args));
  }
}
