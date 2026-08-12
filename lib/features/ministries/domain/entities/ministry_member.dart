import 'package:freezed_annotation/freezed_annotation.dart';

import 'ministry_membership.dart';

part 'ministry_member.freezed.dart';

/// A ministry's leader's view of one request/member — joined with the
/// requester's profile. Fetchable only because RLS grants a leader
/// read access to their own ministry's rows and the requesters' profile
/// rows; there is no client-side "am I the leader" check here.
@freezed
sealed class MinistryMember with _$MinistryMember {
  const factory MinistryMember({
    required String userId,
    required String displayName,
    required MembershipStatus status,
    String? avatarUrl,
  }) = _MinistryMember;
}
