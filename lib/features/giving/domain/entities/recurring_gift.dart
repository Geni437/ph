import 'package:freezed_annotation/freezed_annotation.dart';

part 'recurring_gift.freezed.dart';

enum GivingInterval {
  weekly,
  monthly;

  static GivingInterval fromRaw(String raw) => switch (raw) {
    'weekly' => GivingInterval.weekly,
    _ => GivingInterval.monthly,
  };

  String get label => switch (this) {
    GivingInterval.weekly => 'Weekly',
    GivingInterval.monthly => 'Monthly',
  };
}

enum RecurringGiftStatus {
  active,
  paused,
  canceled;

  static RecurringGiftStatus fromRaw(String raw) => switch (raw) {
    'active' => RecurringGiftStatus.active,
    'paused' => RecurringGiftStatus.paused,
    _ => RecurringGiftStatus.canceled,
  };
}

@freezed
sealed class RecurringGift with _$RecurringGift {
  const factory RecurringGift({
    required String id,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
    required RecurringGiftStatus status,
    required String fundId,
    String? fundName,
  }) = _RecurringGift;
}

extension RecurringGiftX on RecurringGift {
  bool get isActive => status == RecurringGiftStatus.active;
}
