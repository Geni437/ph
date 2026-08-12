// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'giving_payment_service_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(givingPaymentService)
final givingPaymentServiceProvider = GivingPaymentServiceProvider._();

final class GivingPaymentServiceProvider
    extends
        $FunctionalProvider<
          GivingPaymentService,
          GivingPaymentService,
          GivingPaymentService
        >
    with $Provider<GivingPaymentService> {
  GivingPaymentServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'givingPaymentServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$givingPaymentServiceHash();

  @$internal
  @override
  $ProviderElement<GivingPaymentService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GivingPaymentService create(Ref ref) {
    return givingPaymentService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GivingPaymentService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GivingPaymentService>(value),
    );
  }
}

String _$givingPaymentServiceHash() =>
    r'37e0e9278fc05558dcb606de8c33d4a6cc8e215e';
