// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_request_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Submits a new 1-on-1 call request. A one-shot, non-family provider —
/// only one request form is on screen at a time.

@ProviderFor(CallRequestFormViewModel)
final callRequestFormViewModelProvider = CallRequestFormViewModelProvider._();

/// Submits a new 1-on-1 call request. A one-shot, non-family provider —
/// only one request form is on screen at a time.
final class CallRequestFormViewModelProvider
    extends $NotifierProvider<CallRequestFormViewModel, AsyncValue<void>> {
  /// Submits a new 1-on-1 call request. A one-shot, non-family provider —
  /// only one request form is on screen at a time.
  CallRequestFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'callRequestFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$callRequestFormViewModelHash();

  @$internal
  @override
  CallRequestFormViewModel create() => CallRequestFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$callRequestFormViewModelHash() =>
    r'96b858ef4c504a8e270f7d795c6702f2cb928114';

/// Submits a new 1-on-1 call request. A one-shot, non-family provider —
/// only one request form is on screen at a time.

abstract class _$CallRequestFormViewModel extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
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
    element.handleCreate(ref, build);
  }
}
