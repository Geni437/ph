// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_gift_cancel_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by `recurringGiftId` — a list can show several recurring
/// gifts at once, and canceling one shouldn't put every tile's cancel
/// button into a loading state, only that one's. Calls the Edge Function
/// directly rather than through a repository — this is the only write
/// Giving has left outside its own Supabase tables now that Google Play
/// Billing handles the purchase itself, so a whole separate service
/// abstraction (what `GivingPaymentService` was, for Stripe/PayPal)
/// isn't worth keeping for one RPC call.

@ProviderFor(RecurringGiftCancelViewModel)
final recurringGiftCancelViewModelProvider =
    RecurringGiftCancelViewModelFamily._();

/// Family-keyed by `recurringGiftId` — a list can show several recurring
/// gifts at once, and canceling one shouldn't put every tile's cancel
/// button into a loading state, only that one's. Calls the Edge Function
/// directly rather than through a repository — this is the only write
/// Giving has left outside its own Supabase tables now that Google Play
/// Billing handles the purchase itself, so a whole separate service
/// abstraction (what `GivingPaymentService` was, for Stripe/PayPal)
/// isn't worth keeping for one RPC call.
final class RecurringGiftCancelViewModelProvider
    extends $NotifierProvider<RecurringGiftCancelViewModel, AsyncValue<void>> {
  /// Family-keyed by `recurringGiftId` — a list can show several recurring
  /// gifts at once, and canceling one shouldn't put every tile's cancel
  /// button into a loading state, only that one's. Calls the Edge Function
  /// directly rather than through a repository — this is the only write
  /// Giving has left outside its own Supabase tables now that Google Play
  /// Billing handles the purchase itself, so a whole separate service
  /// abstraction (what `GivingPaymentService` was, for Stripe/PayPal)
  /// isn't worth keeping for one RPC call.
  RecurringGiftCancelViewModelProvider._({
    required RecurringGiftCancelViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recurringGiftCancelViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recurringGiftCancelViewModelHash();

  @override
  String toString() {
    return r'recurringGiftCancelViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RecurringGiftCancelViewModel create() => RecurringGiftCancelViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecurringGiftCancelViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recurringGiftCancelViewModelHash() =>
    r'f5e22bb8d80379ceb44dc43bdfe265875baa572a';

/// Family-keyed by `recurringGiftId` — a list can show several recurring
/// gifts at once, and canceling one shouldn't put every tile's cancel
/// button into a loading state, only that one's. Calls the Edge Function
/// directly rather than through a repository — this is the only write
/// Giving has left outside its own Supabase tables now that Google Play
/// Billing handles the purchase itself, so a whole separate service
/// abstraction (what `GivingPaymentService` was, for Stripe/PayPal)
/// isn't worth keeping for one RPC call.

final class RecurringGiftCancelViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          RecurringGiftCancelViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  RecurringGiftCancelViewModelFamily._()
    : super(
        retry: null,
        name: r'recurringGiftCancelViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by `recurringGiftId` — a list can show several recurring
  /// gifts at once, and canceling one shouldn't put every tile's cancel
  /// button into a loading state, only that one's. Calls the Edge Function
  /// directly rather than through a repository — this is the only write
  /// Giving has left outside its own Supabase tables now that Google Play
  /// Billing handles the purchase itself, so a whole separate service
  /// abstraction (what `GivingPaymentService` was, for Stripe/PayPal)
  /// isn't worth keeping for one RPC call.

  RecurringGiftCancelViewModelProvider call(String recurringGiftId) =>
      RecurringGiftCancelViewModelProvider._(
        argument: recurringGiftId,
        from: this,
      );

  @override
  String toString() => r'recurringGiftCancelViewModelProvider';
}

/// Family-keyed by `recurringGiftId` — a list can show several recurring
/// gifts at once, and canceling one shouldn't put every tile's cancel
/// button into a loading state, only that one's. Calls the Edge Function
/// directly rather than through a repository — this is the only write
/// Giving has left outside its own Supabase tables now that Google Play
/// Billing handles the purchase itself, so a whole separate service
/// abstraction (what `GivingPaymentService` was, for Stripe/PayPal)
/// isn't worth keeping for one RPC call.

abstract class _$RecurringGiftCancelViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get recurringGiftId => _$args;

  AsyncValue<void> build(String recurringGiftId);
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
