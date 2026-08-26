import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/paypal_checkout.dart';
import '../../domain/entities/recurring_gift.dart';
import '../../domain/repositories/giving_payment_service.dart';

part 'giving_payment_service_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Giving is not configured.',
);

class GivingPaymentServiceImpl implements GivingPaymentService {
  GivingPaymentServiceImpl(this._client);

  final SupabaseClient? _client;

  @override
  Future<Result<PaypalCheckout>> createOneTimeCheckout({
    required String fundId,
    required int amountCents,
    required String currency,
  }) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      final response = await client.functions.invoke(
        'create-paypal-order',
        body: {'fundId': fundId, 'amountCents': amountCents, 'currency': currency},
      );
      final data = response.data as Map<String, dynamic>;
      return Result.success(
        PaypalCheckout(
          id: data['orderId'] as String,
          approveUrl: data['approveUrl'] as String,
        ),
      );
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> captureOneTimeCheckout(String orderId) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      await client.functions.invoke(
        'capture-paypal-order',
        body: {'orderId': orderId},
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<PaypalCheckout>> createRecurringCheckout({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  }) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      final response = await client.functions.invoke(
        'create-paypal-subscription',
        body: {
          'fundId': fundId,
          'amountCents': amountCents,
          'currency': currency,
          'interval': interval.name,
        },
      );
      final data = response.data as Map<String, dynamic>;
      return Result.success(
        PaypalCheckout(
          id: data['subscriptionId'] as String,
          approveUrl: data['approveUrl'] as String,
        ),
      );
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> confirmRecurringCheckout(String subscriptionId) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      await client.functions.invoke(
        'confirm-paypal-subscription',
        body: {'subscriptionId': subscriptionId},
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> cancelRecurringGift(String recurringGiftId) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      await client.functions.invoke(
        'cancel-paypal-subscription',
        body: {'recurringGiftId': recurringGiftId},
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }
}

@riverpod
GivingPaymentService givingPaymentService(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return GivingPaymentServiceImpl(client);
}
