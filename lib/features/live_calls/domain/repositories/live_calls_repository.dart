import '../../../../core/error/result.dart';
import '../entities/admin_staff.dart';
import '../entities/call_request.dart';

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
}
