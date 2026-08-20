// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_request_decision_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin's approve/decline/reschedule/assign action on one request.
/// Family-keyed by `requestId` — a dashboard list must let one row's
/// action show a loading state without freezing every other row's,
/// same reasoning `MembershipDecisionViewModel` used.

@ProviderFor(CallRequestDecisionViewModel)
final callRequestDecisionViewModelProvider =
    CallRequestDecisionViewModelFamily._();

/// An admin's approve/decline/reschedule/assign action on one request.
/// Family-keyed by `requestId` — a dashboard list must let one row's
/// action show a loading state without freezing every other row's,
/// same reasoning `MembershipDecisionViewModel` used.
final class CallRequestDecisionViewModelProvider
    extends $NotifierProvider<CallRequestDecisionViewModel, AsyncValue<void>> {
  /// An admin's approve/decline/reschedule/assign action on one request.
  /// Family-keyed by `requestId` — a dashboard list must let one row's
  /// action show a loading state without freezing every other row's,
  /// same reasoning `MembershipDecisionViewModel` used.
  CallRequestDecisionViewModelProvider._({
    required CallRequestDecisionViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'callRequestDecisionViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$callRequestDecisionViewModelHash();

  @override
  String toString() {
    return r'callRequestDecisionViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CallRequestDecisionViewModel create() => CallRequestDecisionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CallRequestDecisionViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$callRequestDecisionViewModelHash() =>
    r'dd688dfcc8cce083092ecc3d8b2487300551957a';

/// An admin's approve/decline/reschedule/assign action on one request.
/// Family-keyed by `requestId` — a dashboard list must let one row's
/// action show a loading state without freezing every other row's,
/// same reasoning `MembershipDecisionViewModel` used.

final class CallRequestDecisionViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          CallRequestDecisionViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  CallRequestDecisionViewModelFamily._()
    : super(
        retry: null,
        name: r'callRequestDecisionViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin's approve/decline/reschedule/assign action on one request.
  /// Family-keyed by `requestId` — a dashboard list must let one row's
  /// action show a loading state without freezing every other row's,
  /// same reasoning `MembershipDecisionViewModel` used.

  CallRequestDecisionViewModelProvider call(String requestId) =>
      CallRequestDecisionViewModelProvider._(argument: requestId, from: this);

  @override
  String toString() => r'callRequestDecisionViewModelProvider';
}

/// An admin's approve/decline/reschedule/assign action on one request.
/// Family-keyed by `requestId` — a dashboard list must let one row's
/// action show a loading state without freezing every other row's,
/// same reasoning `MembershipDecisionViewModel` used.

abstract class _$CallRequestDecisionViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get requestId => _$args;

  AsyncValue<void> build(String requestId);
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
