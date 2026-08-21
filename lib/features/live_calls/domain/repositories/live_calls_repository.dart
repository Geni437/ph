import '../../../../core/error/result.dart';
import '../entities/admin_staff.dart';
import '../entities/call_request.dart';
import '../entities/group_call.dart';
import '../entities/group_call_participant.dart';

/// 1-on-1 call requests, plus the admin-staff lookup that backs the
/// "which admin" picker (both member-facing and admin-facing). Group
/// calls are a separate phase and will extend this interface, not
/// replace it. Agora token minting is deliberately not here — see
/// `AgoraCallService`, same "the odd one out" split `GivingPaymentService`
/// uses for Stripe.
abstract class LiveCallsRepository {
  /// Every admin, for the request-a-call picker and the admin assign action.
  Future<Result<List<AdminStaff>>> getAdminStaff();

  /// The signed-in member's own requests, every status — the My Calls
  /// screen partitions by [CallRequestX.stage] client-side.
  Future<Result<List<CallRequest>>> getMyCallRequests(String userId);

  /// One request by id, for the detail/in-call screens to poll status
  /// against (e.g. whether it's been approved yet, or ended by the host).
  Future<Result<CallRequest>> getCallRequest(String requestId);

  /// Always lands on `pending` — only an admin can move it further.
  Future<Result<void>> requestCall({
    required String requesterId,
    required DateTime preferredTime,
    required String reason,
    String? assignedAdminId,
  });

  /// Requester-initiated only, and only while the call hasn't started.
  Future<Result<void>> cancelCallRequest({
    required String requestId,
    required String requesterId,
  });

  /// Every request, every status — the admin dashboard partitions by
  /// [CallRequestX.stage] client-side, same convention as
  /// `getMinistryMembers`.
  Future<Result<List<CallRequest>>> getAdminCallRequests();

  /// Approve or decline. On approve, [assignedAdminId] defaults to
  /// [decidedBy] server-side reasoning lives in the impl — an approved
  /// request can never be left unassigned.
  Future<Result<void>> decideCallRequest({
    required String requestId,
    required String decidedBy,
    required bool approve,
    String? assignedAdminId,
    DateTime? scheduledTime,
  });

  Future<Result<void>> rescheduleCallRequest({
    required String requestId,
    required DateTime newTime,
  });

  Future<Result<void>> assignCallRequest({
    required String requestId,
    required String adminId,
  });

  /// Flips `call_started_at`/`call_ended_at` — called by the in-call
  /// screen's session controller on join/leave, not a decision action.
  Future<Result<void>> markCallStarted(String requestId);

  Future<Result<void>> markCallEnded(String requestId);

  // --- Group calls ---

  /// Every session, every status — browsable by any member (RLS grants
  /// open select) and the admin dashboard's Group tab partitions by
  /// [GroupCallX.stage] client-side, same convention as [getAdminCallRequests].
  Future<Result<List<GroupCall>>> getGroupCalls();

  Future<Result<GroupCall>> getGroupCall(String groupCallId);

  /// Null if the signed-in user has never requested/joined (or has since
  /// left, since that deletes the row) — same shape as
  /// `MinistriesRepository.getMyMembership`.
  Future<Result<GroupCallParticipant?>> getMyParticipation({
    required String groupCallId,
    required String userId,
  });

  /// Inserts a participant row. [isOpenSession] decides the status this
  /// lands on ('approved' for an open session, 'pending' otherwise) —
  /// the caller already has the [GroupCall] in memory, so this avoids a
  /// second fetch; the RLS `group_call_participants_self_insert` policy
  /// independently re-derives and enforces the same rule server-side, so
  /// a stale/wrong value here is rejected, not trusted.
  Future<Result<void>> joinOrRequestGroupCall({
    required String groupCallId,
    required String userId,
    required bool isOpenSession,
  });

  /// Deletes the row outright — leaving isn't a status, same as
  /// `ministry_members`.
  Future<Result<void>> leaveGroupCall({
    required String groupCallId,
    required String userId,
  });

  /// Every participant row for one session, joined with each user's
  /// profile — host/admin-only in practice (enforced by RLS; a fellow
  /// approved participant only ever sees other *approved* rows via the
  /// separate `group_call_participants_fellow_select` policy, which this
  /// same method also serves).
  Future<Result<List<GroupCallParticipant>>> getGroupCallParticipants(
    String groupCallId,
  );

  Future<Result<void>> decideGroupCallParticipant({
    required String groupCallId,
    required String userId,
    required String decidedBy,
    required bool approve,
  });

  /// Admin authoring.
  Future<Result<void>> createGroupCall(Map<String, dynamic> data);

  Future<Result<void>> updateGroupCall(String groupCallId, Map<String, dynamic> data);

  Future<Result<void>> cancelGroupCall(String groupCallId);

  /// Same "first joiner flips it" reasoning as [markCallStarted] — safe
  /// to call from every participant's first join, not just one.
  Future<Result<void>> markGroupCallStarted(String groupCallId);

  /// Host-only in intent (enforced by RLS's admin-wide policy, not a
  /// client-side check) — ends the session for every participant, who
  /// each notice via their own in-call screen polling this row.
  Future<Result<void>> endGroupCall(String groupCallId);

  /// Count of pending 1-on-1 requests + pending group join requests
  /// across every session — backs `VideoCallsQueueRow`'s combined badge.
  Future<Result<int>> getPendingGroupCallParticipantCount();
}
