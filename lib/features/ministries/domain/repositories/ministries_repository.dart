import '../../../../core/error/result.dart';
import '../entities/ministry.dart';
import '../entities/ministry_category.dart';
import '../entities/ministry_member.dart';
import '../entities/ministry_membership.dart';

/// One repository — membership approval is still just reads/writes on
/// `ministry_members`, no external service involved (unlike
/// `GivingRepository`'s split with `GivingPaymentService`), the same
/// shape `EventsRepository` used for RSVPs.
abstract class MinistriesRepository {
  Future<Result<List<Ministry>>> getMinistries();

  Future<Result<Ministry>> getMinistry(String ministryId);

  Future<Result<List<MinistryCategory>>> getMinistryCategories();

  /// Null if the signed-in user has never requested to join (or has
  /// since left/been removed, since that deletes the row).
  Future<Result<MinistryMembership?>> getMyMembership({
    required String userId,
    required String ministryId,
  });

  /// Ministries the signed-in user is an `approved` member of.
  Future<Result<List<Ministry>>> getMyMinistries(String userId);

  /// Upserts on `(ministry_id, user_id)` to `pending` — also how a
  /// member re-requests after being declined.
  Future<Result<void>> requestToJoin({
    required String userId,
    required String ministryId,
  });

  /// Deletes the row outright — leaving isn't a status.
  Future<Result<void>> leaveMinistry({
    required String userId,
    required String ministryId,
  });

  /// Every request/member row for one ministry, joined with the
  /// requester's profile — leader-only in practice, enforced by RLS,
  /// not by a client-side check here. The screen splits pending/approved
  /// into tabs client-side rather than this being two separate fetches.
  Future<Result<List<MinistryMember>>> getMinistryMembers(String ministryId);

  Future<Result<void>> decideMembership({
    required String ministryId,
    required String userId,
    required String decidedBy,
    required bool approve,
  });

  /// Deletes an existing member's row outright — same reasoning as
  /// `leaveMinistry`, just leader/admin-initiated instead of self.
  Future<Result<void>> removeMember({
    required String ministryId,
    required String userId,
  });

  /// Admin authoring.
  Future<Result<void>> createMinistry(Map<String, dynamic> data);

  Future<Result<void>> updateMinistry(String ministryId, Map<String, dynamic> data);

  Future<Result<void>> deleteMinistry(String ministryId);

  /// Count of pending requests across every ministry — used by the
  /// Overview dashboard's approvals summary. Unlike [getMinistryMembers],
  /// this isn't scoped to one ministry and returns a count, not rows.
  Future<Result<int>> getPendingMembershipCount();
}
