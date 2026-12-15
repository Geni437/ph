import '../../../../core/error/result.dart';
import '../entities/testimony.dart';

abstract class TestimoniesRepository {
  /// Published testimonies, newest first, with counts and my reaction.
  Future<Result<List<Testimony>>> published({int limit = 30});

  /// One published testimony (null data when unpublished or deleted).
  Future<Result<Testimony?>> testimony(String id);

  /// Sets the member's reaction; null takes it back.
  Future<Result<void>> react(String testimonyId, String userId, ReactionKind? kind);

  // Staff
  Future<Result<List<Testimony>>> all();
  Future<Result<void>> save(TestimonyDraft draft, {String? authorId});
  Future<Result<void>> delete(String id);
  Future<Result<void>> setPublished(String id, {required bool published});
}
