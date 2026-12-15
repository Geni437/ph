import '../../../../core/error/result.dart';
import '../entities/admin_prayer_request.dart';
import '../entities/prayer_request.dart';
import '../entities/prayer_wall_post.dart';

/// Prayer requests (migration 00079). Members ask, follow and withdraw their
/// own requests and pray for wall requests; pastors (admins) reply, answer
/// and hide wall posts. Row-level security enforces who may do what.
abstract class PrayerRepository {
  Future<Result<void>> ask({
    required String userId,
    required String message,
    required bool isAnonymous,
    required bool shareOnWall,
  });

  /// The member's own requests, newest first.
  Future<Result<List<PrayerRequest>>> myRequests(String userId);

  /// Withdraws a pending request. An answered one stays, with a validation
  /// failure that says so.
  Future<Result<void>> withdraw(String id);

  /// The community wall, newest first; [before] pages back in time.
  Future<Result<List<PrayerWallPost>>> wall({int limit = 30, DateTime? before});

  /// "I prayed" (or taking it back). Praying twice is not an error.
  Future<Result<void>> setPrayed(String requestId, String userId, {required bool prayed});

  /// Every request, newest first, with who asked — admins only.
  Future<Result<List<AdminPrayerRequest>>> allRequests();

  Future<Result<void>> reply(String id, String reply, String adminId);

  Future<Result<void>> setStatus(String id, PrayerStatus status);

  Future<Result<void>> setWallHidden(String id, {required bool hidden});
}
