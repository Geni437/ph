import '../../../../core/error/result.dart';
import '../entities/study_note.dart';

/// Domain-owned contract for a member's personal study notes.
abstract class StudyNoteRepository {
  /// Every note the member has taken, newest first — backs "My Notes".
  Future<Result<List<StudyNote>>> getMyNotes({required String userId});

  /// Whole-devotion notes attached to one lesson (never verse-scoped).
  Future<Result<List<StudyNote>>> getNotesForLesson({
    required String userId,
    required String lessonId,
  });

  /// Notes attached to one verse (from either Bible Study's Scripture
  /// step or the standalone Bible reader — same normalized key).
  Future<Result<List<StudyNote>>> getNotesForVerse({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  });

  Future<Result<void>> createLessonNote({
    required String userId,
    required String lessonId,
    required String noteText,
  });

  Future<Result<void>> createVerseNote({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required String noteText,
  });

  Future<Result<void>> deleteNote(String id);
}
