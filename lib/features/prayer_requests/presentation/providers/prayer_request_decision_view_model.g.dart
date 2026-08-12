// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_request_decision_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin's status-change/reply action on one request. Family-keyed
/// by request `id` — a review list must let one row's action show a
/// loading state without freezing every other row's actions too, the
/// same reasoning `MembershipDecisionViewModel` used in Phase 6.

@ProviderFor(PrayerRequestDecisionViewModel)
final prayerRequestDecisionViewModelProvider =
    PrayerRequestDecisionViewModelFamily._();

/// An admin's status-change/reply action on one request. Family-keyed
/// by request `id` — a review list must let one row's action show a
/// loading state without freezing every other row's actions too, the
/// same reasoning `MembershipDecisionViewModel` used in Phase 6.
final class PrayerRequestDecisionViewModelProvider
    extends
        $NotifierProvider<PrayerRequestDecisionViewModel, AsyncValue<void>> {
  /// An admin's status-change/reply action on one request. Family-keyed
  /// by request `id` — a review list must let one row's action show a
  /// loading state without freezing every other row's actions too, the
  /// same reasoning `MembershipDecisionViewModel` used in Phase 6.
  PrayerRequestDecisionViewModelProvider._({
    required PrayerRequestDecisionViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'prayerRequestDecisionViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$prayerRequestDecisionViewModelHash();

  @override
  String toString() {
    return r'prayerRequestDecisionViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PrayerRequestDecisionViewModel create() => PrayerRequestDecisionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PrayerRequestDecisionViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$prayerRequestDecisionViewModelHash() =>
    r'39b03309e035ad8e4487a684235557a076aeec6c';

/// An admin's status-change/reply action on one request. Family-keyed
/// by request `id` — a review list must let one row's action show a
/// loading state without freezing every other row's actions too, the
/// same reasoning `MembershipDecisionViewModel` used in Phase 6.

final class PrayerRequestDecisionViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          PrayerRequestDecisionViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  PrayerRequestDecisionViewModelFamily._()
    : super(
        retry: null,
        name: r'prayerRequestDecisionViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin's status-change/reply action on one request. Family-keyed
  /// by request `id` — a review list must let one row's action show a
  /// loading state without freezing every other row's actions too, the
  /// same reasoning `MembershipDecisionViewModel` used in Phase 6.

  PrayerRequestDecisionViewModelProvider call(String id) =>
      PrayerRequestDecisionViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'prayerRequestDecisionViewModelProvider';
}

/// An admin's status-change/reply action on one request. Family-keyed
/// by request `id` — a review list must let one row's action show a
/// loading state without freezing every other row's actions too, the
/// same reasoning `MembershipDecisionViewModel` used in Phase 6.

abstract class _$PrayerRequestDecisionViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  AsyncValue<void> build(String id);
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
