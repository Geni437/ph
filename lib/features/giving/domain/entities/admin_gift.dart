import 'package:freezed_annotation/freezed_annotation.dart';

import 'gift.dart';

part 'admin_gift.freezed.dart';

/// An admin's view of one charge, joined with the giver's profile —
/// never seen by a regular member (RLS: `gifts_admin_select`, added
/// specifically to give admins the giving-reconciliation visibility
/// Phase 4 never granted). Mirrors `AdminDreamEntry`/`AdminPrayerRequest`'s
/// "admin view = member's own entity plus a joined display name" shape.
@freezed
sealed class AdminGift with _$AdminGift {
  const factory AdminGift({
    required String id,
    required String memberName,
    required int amountCents,
    required String currency,
    required GiftStatus status,
    required DateTime createdAt,
    String? fundName,
  }) = _AdminGift;
}
