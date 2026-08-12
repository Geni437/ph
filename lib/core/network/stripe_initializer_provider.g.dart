// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stripe_initializer_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Configures the Stripe SDK exactly once. Same no-op-when-unconfigured
/// shape as `SupabaseInitializer` — Giving isn't usable without a
/// publishable key, but the app must still boot cleanly without one.

@ProviderFor(StripeInitializer)
final stripeInitializerProvider = StripeInitializerProvider._();

/// Configures the Stripe SDK exactly once. Same no-op-when-unconfigured
/// shape as `SupabaseInitializer` — Giving isn't usable without a
/// publishable key, but the app must still boot cleanly without one.
final class StripeInitializerProvider
    extends $AsyncNotifierProvider<StripeInitializer, bool> {
  /// Configures the Stripe SDK exactly once. Same no-op-when-unconfigured
  /// shape as `SupabaseInitializer` — Giving isn't usable without a
  /// publishable key, but the app must still boot cleanly without one.
  StripeInitializerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stripeInitializerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stripeInitializerHash();

  @$internal
  @override
  StripeInitializer create() => StripeInitializer();
}

String _$stripeInitializerHash() => r'87e9130596783f1c25c99cdf20e58b5890b74775';

/// Configures the Stripe SDK exactly once. Same no-op-when-unconfigured
/// shape as `SupabaseInitializer` — Giving isn't usable without a
/// publishable key, but the app must still boot cleanly without one.

abstract class _$StripeInitializer extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
