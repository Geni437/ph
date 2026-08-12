import 'package:freezed_annotation/freezed_annotation.dart';

part 'ministry_membership.freezed.dart';

enum MembershipStatus {
  pending,
  approved,
  declined;

  static MembershipStatus fromRaw(String raw) => switch (raw) {
    'approved' => MembershipStatus.approved,
    'declined' => MembershipStatus.declined,
    _ => MembershipStatus.pending,
  };

  String get raw => switch (this) {
    MembershipStatus.pending => 'pending',
    MembershipStatus.approved => 'approved',
    MembershipStatus.declined => 'declined',
  };
}

/// The signed-in member's own request/membership for one ministry. Never
/// written directly for anyone else — `ministry_members`' self policies
/// only ever let a member land their own row on `pending`.
@freezed
sealed class MinistryMembership with _$MinistryMembership {
  const factory MinistryMembership({
    required String ministryId,
    required MembershipStatus status,
  }) = _MinistryMembership;
}
