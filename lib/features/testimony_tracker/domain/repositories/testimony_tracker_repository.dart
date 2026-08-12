import '../../../../core/error/result.dart';
import '../entities/community_testimony.dart';
import '../entities/testimony.dart';

/// One repository — reading/writing/moderating are still just reads
/// and writes on a single table, the same shape every prior phase's
/// repository used.
abstract class TestimonyTrackerRepository {
  /// The signed-in member's own testimonies, newest first.
  Future<Result<List<Testimony>>> getMyTestimonies(String userId);

  /// Approved and public — visible to every member, enforced by RLS.
  Future<Result<List<CommunityTestimony>>> getPublicTestimonies();

  /// Every public-marked testimony the caller is allowed to see under
  /// RLS — admin-only in practice, includes pending and approved alike.
  /// A non-admin gets an empty list back, not an error.
  Future<Result<List<CommunityTestimony>>> getTestimoniesForReview();

  /// Always lands as unapproved server-side regardless of caller
  /// input — see `TestimonyTrackerRemoteDataSource.insertTestimony`.
  Future<Result<void>> createTestimony({
    required String userId,
    required String description,
    required bool isPublic,
    String? title,
  });

  /// Same "always unapproved" reasoning as [createTestimony] — this is
  /// what makes editing a previously-approved testimony un-approve it.
  Future<Result<void>> updateTestimony({
    required String id,
    required String description,
    required bool isPublic,
    String? title,
  });

  /// One method, two callers: a member deleting their own testimony
  /// (any state), or an admin moderating/rejecting a public one — RLS
  /// alone decides which succeeds.
  Future<Result<void>> deleteTestimony(String id);

  /// Admin-only in practice, enforced by RLS.
  Future<Result<void>> approveTestimony(String id);
}
