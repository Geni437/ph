import 'package:freezed_annotation/freezed_annotation.dart';

part 'gift.freezed.dart';

enum GiftStatus {
  pending,
  succeeded,
  failed,
  refunded;

  static GiftStatus fromRaw(String raw) => switch (raw) {
    'succeeded' => GiftStatus.succeeded,
    'failed' => GiftStatus.failed,
    'refunded' => GiftStatus.refunded,
    _ => GiftStatus.pending,
  };
}

/// One charge — a single one-time gift, or one successful/failed
/// recurring-gift invoice. Never written by the client; every row comes
/// from a Supabase Edge Function (see `supabase/functions/README.md`).
@freezed
sealed class Gift with _$Gift {
  const factory Gift({
    required String id,
    required int amountCents,
    required String currency,
    required GiftStatus status,
    required DateTime createdAt,
    required String fundId,
    String? fundName,
    String? recurringGiftId,
  }) = _Gift;
}
