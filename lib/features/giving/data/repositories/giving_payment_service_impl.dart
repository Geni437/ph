import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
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
  Future<Result<void>> giveOnce({
    required String fundId,
    required int amountCents,
    required String currency,
  }) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      final response = await client.functions.invoke(
        'create-payment-intent',
        body: {'fundId': fundId, 'amountCents': amountCents, 'currency': currency},
      );
      final clientSecret = (response.data as Map<String, dynamic>)['clientSecret'] as String;

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: AppConfig.appName,
        ),
      );
      await Stripe.instance.presentPaymentSheet();

      return const Result.success(null);
    } on StripeException catch (e) {
      return Result.failure(_failureFromStripeException(e));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> giveRecurring({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  }) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      final setupResponse = await client.functions.invoke('create-setup-intent');
      final setupData = setupResponse.data as Map<String, dynamic>;
      final setupClientSecret = setupData['clientSecret'] as String;
      final customerId = setupData['customerId'] as String;

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          setupIntentClientSecret: setupClientSecret,
          merchantDisplayName: AppConfig.appName,
        ),
      );
      await Stripe.instance.presentPaymentSheet();

      final setupIntent = await Stripe.instance.retrieveSetupIntent(
        setupClientSecret,
      );

      await client.functions.invoke(
        'create-subscription',
        body: {
          'fundId': fundId,
          'amountCents': amountCents,
          'currency': currency,
          'interval': interval.name,
          'customerId': customerId,
          'paymentMethodId': setupIntent.paymentMethodId,
        },
      );

      return const Result.success(null);
    } on StripeException catch (e) {
      return Result.failure(_failureFromStripeException(e));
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
        'cancel-subscription',
        body: {'recurringGiftId': recurringGiftId},
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Failure _failureFromStripeException(StripeException e) {
    final message = e.error.localizedMessage ?? e.error.message ?? 'Payment failed.';
    return Failure.validation(message: message);
  }
}

@riverpod
GivingPaymentService givingPaymentService(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return GivingPaymentServiceImpl(client);
}
