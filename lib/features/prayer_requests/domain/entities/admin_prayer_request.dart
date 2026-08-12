import 'package:freezed_annotation/freezed_annotation.dart';

import 'prayer_request_status.dart';

part 'admin_prayer_request.freezed.dart';

/// The admin/leader-facing view of one request, joined with the
/// requester's profile. `requesterName` is null exactly when the
/// request is anonymous — there is no `userId` on this entity at all,
/// since nothing here should ever let a caller reconstruct an
/// anonymous submitter's identity.
@freezed
sealed class AdminPrayerRequest with _$AdminPrayerRequest {
  const factory AdminPrayerRequest({
    required String id,
    required String message,
    required bool isAnonymous,
    required PrayerRequestStatus status,
    required DateTime createdAt,
    String? requesterName,
    String? ministryId,
    String? ministryName,
    String? adminReply,
  }) = _AdminPrayerRequest;
}
