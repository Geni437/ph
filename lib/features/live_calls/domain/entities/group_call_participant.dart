import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_call_participant.freezed.dart';

enum GroupCallParticipantStatus {
  pending,
  approved,
  declined,
  left;

  static GroupCallParticipantStatus fromRaw(String raw) => switch (raw) {
    'approved' => GroupCallParticipantStatus.approved,
    'declined' => GroupCallParticipantStatus.declined,
    'left' => GroupCallParticipantStatus.left,
    _ => GroupCallParticipantStatus.pending,
  };

  String get raw => switch (this) {
    GroupCallParticipantStatus.pending => 'pending',
    GroupCallParticipantStatus.approved => 'approved',
    GroupCallParticipantStatus.declined => 'declined',
    GroupCallParticipantStatus.left => 'left',
  };
}

/// A group session's roster row, joined with the participant's profile —
/// same shape as `MinistryMember`. Fetchable by the participant
/// themselves (own row), a fellow approved participant (roster view via
/// `is_approved_group_call_participant`), or any admin.
@freezed
sealed class GroupCallParticipant with _$GroupCallParticipant {
  const factory GroupCallParticipant({
    required String userId,
    required String displayName,
    required GroupCallParticipantStatus status,
    String? avatarUrl,
  }) = _GroupCallParticipant;
}
