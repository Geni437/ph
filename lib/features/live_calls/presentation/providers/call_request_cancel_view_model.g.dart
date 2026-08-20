// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_request_cancel_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A requester cancelling their own not-yet-started request. Family-keyed
/// by `requestId` — a My Calls list must let one row's cancel action show
/// a loading state without freezing every other row's, same reasoning
/// `MembershipDecisionViewModel` used.

@ProviderFor(CallRequestCancelViewModel)
final callRequestCancelViewModelProvider = CallRequestCancelViewModelFamily._();

/// A requester cancelling their own not-yet-started request. Family-keyed
/// by `requestId` — a My Calls list must let one row's cancel action show
/// a loading state without freezing every other row's, same reasoning
/// `MembershipDecisionViewModel` used.
final class CallRequestCancelViewModelProvider
    extends $NotifierProvider<CallRequestCancelViewModel, AsyncValue<void>> {
  /// A requester cancelling their own not-yet-started request. Family-keyed
  /// by `requestId` — a My Calls list must let one row's cancel action show
  /// a loading state without freezing every other row's, same reasoning
  /// `MembershipDecisionViewModel` used.
  CallRequestCancelViewModelProvider._({
    required CallRequestCancelViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'callRequestCancelViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$callRequestCancelViewModelHash();

  @override
  String toString() {
    return r'callRequestCancelViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CallRequestCancelViewModel create() => CallRequestCancelViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CallRequestCancelViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$callRequestCancelViewModelHash() =>
    r'2232da246d9d9157b55279bd2ac53c13c5295e4e';

/// A requester cancelling their own not-yet-started request. Family-keyed
/// by `requestId` — a My Calls list must let one row's cancel action show
/// a loading state without freezing every other row's, same reasoning
/// `MembershipDecisionViewModel` used.

final class CallRequestCancelViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          CallRequestCancelViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  CallRequestCancelViewModelFamily._()
    : super(
        retry: null,
        name: r'callRequestCancelViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A requester cancelling their own not-yet-started request. Family-keyed
  /// by `requestId` — a My Calls list must let one row's cancel action show
  /// a loading state without freezing every other row's, same reasoning
  /// `MembershipDecisionViewModel` used.

  CallRequestCancelViewModelProvider call(String requestId) =>
      CallRequestCancelViewModelProvider._(argument: requestId, from: this);

  @override
  String toString() => r'callRequestCancelViewModelProvider';
}

/// A requester cancelling their own not-yet-started request. Family-keyed
/// by `requestId` — a My Calls list must let one row's cancel action show
/// a loading state without freezing every other row's, same reasoning
/// `MembershipDecisionViewModel` used.

abstract class _$CallRequestCancelViewModel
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
