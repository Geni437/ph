// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'giving_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Orchestrates a one-time or recurring gift through PayPal's two-step
/// checkout: `startOneTime`/`startRecurring` create the order/subscription
/// and return where to send the member for approval; `completeOneTime`/
/// `completeRecurring` finalize it once `PaypalCheckoutScreen` reports
/// approval. Same `AsyncValue<void>`-as-in-flight signal shape as
/// `LoginViewModel`.

@ProviderFor(GivingViewModel)
final givingViewModelProvider = GivingViewModelProvider._();

/// Orchestrates a one-time or recurring gift through PayPal's two-step
/// checkout: `startOneTime`/`startRecurring` create the order/subscription
/// and return where to send the member for approval; `completeOneTime`/
/// `completeRecurring` finalize it once `PaypalCheckoutScreen` reports
/// approval. Same `AsyncValue<void>`-as-in-flight signal shape as
/// `LoginViewModel`.
final class GivingViewModelProvider
    extends $NotifierProvider<GivingViewModel, AsyncValue<void>> {
  /// Orchestrates a one-time or recurring gift through PayPal's two-step
  /// checkout: `startOneTime`/`startRecurring` create the order/subscription
  /// and return where to send the member for approval; `completeOneTime`/
  /// `completeRecurring` finalize it once `PaypalCheckoutScreen` reports
  /// approval. Same `AsyncValue<void>`-as-in-flight signal shape as
  /// `LoginViewModel`.
  GivingViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'givingViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$givingViewModelHash();

  @$internal
  @override
  GivingViewModel create() => GivingViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$givingViewModelHash() => r'8a98d43a5be1278519c53d87135b5c52694f1091';

/// Orchestrates a one-time or recurring gift through PayPal's two-step
/// checkout: `startOneTime`/`startRecurring` create the order/subscription
/// and return where to send the member for approval; `completeOneTime`/
/// `completeRecurring` finalize it once `PaypalCheckoutScreen` reports
/// approval. Same `AsyncValue<void>`-as-in-flight signal shape as
/// `LoginViewModel`.

abstract class _$GivingViewModel extends $Notifier<AsyncValue<void>> {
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
