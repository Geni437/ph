import '../../../../core/error/result.dart';
import '../entities/category.dart';
import '../entities/sermon.dart';
import '../entities/sermon_progress.dart';

/// Domain-owned contract for sermons/podcasts/live-church content. One
/// repository rather than several, since every read method here is
/// "read/write one Supabase table" for a single cohesive concept (sermon
/// content and a signed-in user's interaction with it) — the same
/// reasoning `ChurchHubRepository` used in Phase 2.
abstract class LiveChurchRepository {
  Future<Result<List<Sermon>>> getSermons();

  Future<Result<Sermon>> getSermon(String sermonId);

  Future<Result<List<Category>>> getCategories();

  /// Newest-updated first. Both "History" and "Continue Watching" are
  /// derived views over this one list at the presentation layer. Takes
  /// [userId] explicitly (like `ProfileRepository.getProfile`) rather than
  /// reaching into the auth feature itself.
  Future<Result<List<SermonProgress>>> getPlaybackHistory(String userId);

  Future<Result<void>> savePlaybackProgress({
    required String userId,
    required String sermonId,
    required int positionSeconds,
    int? durationSeconds,
  });

  Future<Result<List<Sermon>>> getBookmarkedSermons(String userId);

  Future<Result<void>> addBookmark({
    required String userId,
    required String sermonId,
  });

  Future<Result<void>> removeBookmark({
    required String userId,
    required String sermonId,
  });

  /// Bumps `sermons.view_count` by one via a `SECURITY DEFINER` RPC — a
  /// member can't otherwise UPDATE a sermon row, so a raw `.update()`
  /// call would be rejected by RLS.
  Future<Result<void>> incrementViewCount(String sermonId);

  /// Admin authoring — a sermon and a "podcast" are the same row (see
  /// `Sermon.hasAudio`/`hasVideo`); there is no separate podcasts table.
  Future<Result<void>> createSermon(Map<String, dynamic> data);

  Future<Result<void>> updateSermon(String sermonId, Map<String, dynamic> data);

  Future<Result<void>> deleteSermon(String sermonId);
}
