import '../../../../core/error/result.dart';
import '../entities/admin_dream_entry.dart';
import '../entities/dream_entry.dart';
import '../entities/dream_mood.dart';
import '../entities/dream_tag.dart';

/// One repository — reviewing/replying is still just reads/writes on
/// two small tables, no external service involved, the same shape
/// every prior phase's repository used.
abstract class DreamJournalRepository {
  Future<Result<List<DreamTag>>> getTags();

  /// The signed-in member's own entries, newest dream-date first.
  Future<Result<List<DreamEntry>>> getMyEntries(String userId);

  Future<Result<void>> createEntry({
    required String userId,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
  });

  /// The first update-an-existing-record method in this codebase's
  /// member-facing surface — every prior phase's member writes were
  /// either insert-only or a simple toggle.
  Future<Result<void>> updateEntry({
    required String id,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
  });

  Future<Result<void>> deleteEntry(String id);

  /// Every entry the caller is allowed to see under RLS — an admin
  /// sees only entries with `is_shared = true`; a non-admin gets an
  /// empty list back, not an error. Admin-only in practice, enforced
  /// server-side, not by a client-side check here.
  Future<Result<List<AdminDreamEntry>>> getSharedEntriesForReview();

  /// Admin-only in practice, enforced by RLS.
  Future<Result<void>> submitInterpretationReply({
    required String id,
    required String reply,
    required String repliedBy,
  });
}
