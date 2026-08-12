import '../../../../core/error/result.dart';
import '../entities/admin_prayer_request.dart';
import '../entities/prayer_request.dart';
import '../entities/prayer_request_status.dart';

/// One repository — reviewing/deciding on a request is still just
/// reads/writes on `prayer_requests`, no external service involved, the
/// same shape `MinistriesRepository`/`EventsRepository` used.
abstract class PrayerRequestsRepository {
  /// `userId` is ignored by the datasource when [isAnonymous] is true —
  /// the insert always sends a null `user_id` in that case, so a caller
  /// mistake here can never leak identity.
  Future<Result<void>> submitRequest({
    required String userId,
    required String message,
    required bool isAnonymous,
    String? ministryId,
  });

  /// The signed-in member's own non-anonymous submissions, newest first.
  Future<Result<List<PrayerRequest>>> getMyPrayerRequests(String userId);

  /// Every row visible to the caller under RLS — an admin sees all, a
  /// ministry leader sees only their ministry's tagged rows. Leader-only
  /// in practice, enforced server-side, not by a client-side check here.
  Future<Result<List<AdminPrayerRequest>>> getPrayerRequestsForReview();

  /// Admin-only in practice, enforced by RLS.
  Future<Result<void>> updateStatus({
    required String id,
    required PrayerRequestStatus status,
  });

  /// Admin-only in practice, enforced by RLS.
  Future<Result<void>> submitReply({
    required String id,
    required String reply,
    required String repliedBy,
  });
}
