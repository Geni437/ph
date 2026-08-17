import 'package:freezed_annotation/freezed_annotation.dart';

import 'recurring_gift.dart';

part 'admin_recurring_gift.freezed.dart';

/// An admin's view of one recurring-gift subscription, joined with the
/// giver's profile — see `AdminGift` for the reasoning.
@freezed
sealed class AdminRecurringGift with _$AdminRecurringGift {
  const factory AdminRecurringGift({
    required String id,
    required String memberName,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
    required RecurringGiftStatus status,
    String? fundName,
  }) = _AdminRecurringGift;
}
