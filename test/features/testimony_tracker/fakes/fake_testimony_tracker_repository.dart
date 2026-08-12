import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/testimony_tracker/domain/entities/community_testimony.dart';
import 'package:kingdom_platform/features/testimony_tracker/domain/entities/testimony.dart';
import 'package:kingdom_platform/features/testimony_tracker/domain/repositories/testimony_tracker_repository.dart';

final Testimony testTestimony = Testimony(
  id: 't1',
  title: 'Healed from a long illness',
  description: 'After months of prayer, I was completely healed.',
  isPublic: true,
  isApproved: true,
  createdAt: DateTime(2026, 8, 10),
);

final CommunityTestimony testCommunityTestimony = CommunityTestimony(
  id: 't1',
  posterName: 'Jane Doe',
  title: 'Healed from a long illness',
  description: 'After months of prayer, I was completely healed.',
  isApproved: true,
  createdAt: DateTime(2026, 8, 10),
);

final CommunityTestimony testPendingCommunityTestimony = CommunityTestimony(
  id: 't2',
  posterName: 'John Smith',
  description: 'Restored a relationship I thought was broken beyond repair.',
  isApproved: false,
  createdAt: DateTime(2026, 8, 9),
);

/// Hand-written test double — same pattern as
/// `FakeDreamJournalRepository`.
class FakeTestimonyTrackerRepository implements TestimonyTrackerRepository {
  FakeTestimonyTrackerRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<Testimony> myTestimoniesToReturn = [testTestimony];
  List<CommunityTestimony> publicTestimoniesToReturn = [testCommunityTestimony];
  List<CommunityTestimony> reviewTestimoniesToReturn = [
    testCommunityTestimony,
    testPendingCommunityTestimony,
  ];
  int getTestimoniesForReviewCallCount = 0;
  int getPublicTestimoniesCallCount = 0;
  String? lastCreatedUserId;
  String? lastUpdatedId;
  String? lastDeletedId;
  String? lastApprovedId;

  @override
  Future<Result<List<Testimony>>> getMyTestimonies(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(myTestimoniesToReturn);
  }

  @override
  Future<Result<List<CommunityTestimony>>> getPublicTestimonies() async {
    getPublicTestimoniesCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(publicTestimoniesToReturn);
  }

  @override
  Future<Result<List<CommunityTestimony>>> getTestimoniesForReview() async {
    getTestimoniesForReviewCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(reviewTestimoniesToReturn);
  }

  @override
  Future<Result<void>> createTestimony({
    required String userId,
    required String description,
    required bool isPublic,
    String? title,
  }) async {
    lastCreatedUserId = userId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateTestimony({
    required String id,
    required String description,
    required bool isPublic,
    String? title,
  }) async {
    lastUpdatedId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteTestimony(String id) async {
    lastDeletedId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> approveTestimony(String id) async {
    lastApprovedId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
