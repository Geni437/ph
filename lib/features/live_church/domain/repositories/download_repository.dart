import '../../../../core/error/result.dart';
import '../entities/sermon.dart';

/// Deliberately separate from `LiveChurchRepository` — this is
/// device-local-filesystem management, not a Supabase read/write, so it
/// doesn't fit "one repository, one Supabase table each" the way every
/// other repository in this codebase does.
abstract class DownloadRepository {
  /// Downloads [sermon]'s `audioUrl` to local storage, reporting progress
  /// in `[0, 1]` via [onProgress]. Video is never downloaded — only audio
  /// (see the phase plan for why).
  Future<Result<String>> downloadSermonAudio(
    Sermon sermon, {
    void Function(double progress)? onProgress,
  });

  Future<Result<void>> deleteDownload(String sermonId);

  /// Null if [sermonId] hasn't been downloaded (or the file went missing).
  Future<String?> getLocalPath(String sermonId);

  Future<bool> isDownloaded(String sermonId);
}
