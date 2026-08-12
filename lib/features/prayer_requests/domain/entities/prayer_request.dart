import 'package:freezed_annotation/freezed_annotation.dart';

import 'prayer_request_status.dart';

part 'prayer_request.freezed.dart';

/// The signed-in member's own submitted request. Never returned for an
/// anonymous submission of someone else's — `getMyPrayerRequests` only
/// ever returns rows where `user_id` is the caller's own, which an
/// anonymous row (by construction) never is.
@freezed
sealed class PrayerRequest with _$PrayerRequest {
  const factory PrayerRequest({
    required String id,
    required String message,
    required PrayerRequestStatus status,
    required DateTime createdAt,
    String? ministryId,
    String? ministryName,
    String? adminReply,
    DateTime? repliedAt,
  }) = _PrayerRequest;
}
