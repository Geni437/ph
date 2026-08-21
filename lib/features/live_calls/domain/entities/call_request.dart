import 'package:freezed_annotation/freezed_annotation.dart';

import 'call_lifecycle_stage.dart';

part 'call_request.freezed.dart';

enum CallRequestStatus {
  pending,
  approved,
  declined,
  cancelled;

  static CallRequestStatus fromRaw(String raw) => switch (raw) {
    'approved' => CallRequestStatus.approved,
    'declined' => CallRequestStatus.declined,
    'cancelled' => CallRequestStatus.cancelled,
    _ => CallRequestStatus.pending,
  };

  String get raw => switch (this) {
    CallRequestStatus.pending => 'pending',
    CallRequestStatus.approved => 'approved',
    CallRequestStatus.declined => 'declined',
    CallRequestStatus.cancelled => 'cancelled',
  };
}

/// A 1-on-1 call request, joined with the requester's (and, once
/// assigned, the admin's) profile. Fetchable by the requester themselves
/// (own row only) or by any admin (dashboard-wide) — RLS is the only
/// authorization; there is no client-side role check.
@freezed
sealed class CallRequest with _$CallRequest {
  const factory CallRequest({
    required String id,
    required String requesterId,
    required String requesterName,
    required DateTime preferredTime,
    required String reason,
    required CallRequestStatus status,
    String? requesterAvatarUrl,
    String? assignedAdminId,
    String? assignedAdminName,
    DateTime? scheduledTime,
    DateTime? previousScheduledTime,
    DateTime? callStartedAt,
    DateTime? callEndedAt,
  }) = _CallRequest;
}

extension CallRequestX on CallRequest {
  CallLifecycleStage get stage {
    if (status == CallRequestStatus.pending) return CallLifecycleStage.pending;
    if (status == CallRequestStatus.declined || status == CallRequestStatus.cancelled) {
      return CallLifecycleStage.cancelled;
    }
    if (callEndedAt != null) return CallLifecycleStage.completed;
    if (callStartedAt != null) return CallLifecycleStage.active;
    return CallLifecycleStage.upcoming;
  }

  /// Mirrors the mint-agora-token Edge Function's own join check, so the
  /// "Join Call" button doesn't appear only to 403 when tapped.
  bool get canJoin => status == CallRequestStatus.approved && callEndedAt == null;

  bool get isStartingSoon =>
      stage == CallLifecycleStage.upcoming &&
      isWithinStartingSoonWindow(scheduledTime ?? preferredTime);
}
