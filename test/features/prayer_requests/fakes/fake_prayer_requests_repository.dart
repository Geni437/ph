import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/admin_prayer_request.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/prayer_request.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/prayer_request_status.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/repositories/prayer_requests_repository.dart';

final PrayerRequest testPrayerRequest = PrayerRequest(
  id: 'pr1',
  message: 'Please pray for my family.',
  status: PrayerRequestStatus.received,
  createdAt: DateTime(2026, 8),
);

final AdminPrayerRequest testAdminPrayerRequest = AdminPrayerRequest(
  id: 'pr1',
  message: 'Please pray for my family.',
  isAnonymous: false,
  status: PrayerRequestStatus.received,
  createdAt: DateTime(2026, 8),
  requesterName: 'Jane Doe',
  ministryId: 'm1',
  ministryName: 'Worship Team',
);

final AdminPrayerRequest testAnonymousAdminPrayerRequest = AdminPrayerRequest(
  id: 'pr2',
  message: 'Struggling lately, please pray.',
  isAnonymous: true,
  status: PrayerRequestStatus.praying,
  createdAt: DateTime(2026, 8, 2),
);

/// Hand-written test double — same pattern as `FakeMinistriesRepository`.
class FakePrayerRequestsRepository implements PrayerRequestsRepository {
  FakePrayerRequestsRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<PrayerRequest> myRequestsToReturn = [testPrayerRequest];
  List<AdminPrayerRequest> reviewRequestsToReturn = [
    testAdminPrayerRequest,
    testAnonymousAdminPrayerRequest,
  ];
  int getPrayerRequestsForReviewCallCount = 0;
  ({String userId, String message, bool isAnonymous, String? ministryId})?
  lastSubmitArgs;
  ({String id, PrayerRequestStatus status})? lastStatusArgs;
  ({String id, String reply, String repliedBy})? lastReplyArgs;

  @override
  Future<Result<void>> submitRequest({
    required String userId,
    required String message,
    required bool isAnonymous,
    String? ministryId,
  }) async {
    lastSubmitArgs = (
      userId: userId,
      message: message,
      isAnonymous: isAnonymous,
      ministryId: ministryId,
    );
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<PrayerRequest>>> getMyPrayerRequests(
    String userId,
  ) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(myRequestsToReturn);
  }

  @override
  Future<Result<List<AdminPrayerRequest>>> getPrayerRequestsForReview() async {
    getPrayerRequestsForReviewCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(reviewRequestsToReturn);
  }

  @override
  Future<Result<void>> updateStatus({
    required String id,
    required PrayerRequestStatus status,
  }) async {
    lastStatusArgs = (id: id, status: status);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> submitReply({
    required String id,
    required String reply,
    required String repliedBy,
  }) async {
    lastReplyArgs = (id: id, reply: reply, repliedBy: repliedBy);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
