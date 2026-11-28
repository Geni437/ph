import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/study_note.dart';
import 'package:kingdom_platform/features/bible_study/domain/repositories/study_note_repository.dart';

/// Hand-written test double — keeps notes in-memory so a test can assert
/// both the returned list and what was written.
class FakeStudyNoteRepository implements StudyNoteRepository {
  FakeStudyNoteRepository({this.failureToReturn});

  Failure? failureToReturn;
  final List<StudyNote> notes = [];
  int _nextId = 0;

  @override
  Future<Result<List<StudyNote>>> getMyNotes({required String userId}) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(notes);
  }

  @override
  Future<Result<List<StudyNote>>> getNotesForLesson({
    required String userId,
    required String lessonId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      notes.where((n) => n.lessonId == lessonId).toList(),
    );
  }

  @override
  Future<Result<List<StudyNote>>> getNotesForVerse({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      notes
          .where(
            (n) => n.book == book && n.chapter == chapter && n.verse == verse,
          )
          .toList(),
    );
  }

  @override
  Future<Result<void>> createLessonNote({
    required String userId,
    required String lessonId,
    required String noteText,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    notes.insert(
      0,
      StudyNote(
        id: 'note-${_nextId++}',
        lessonId: lessonId,
        noteText: noteText,
        createdAt: DateTime.now(),
      ),
    );
    return const Result.success(null);
  }

  @override
  Future<Result<void>> createVerseNote({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required String noteText,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    notes.insert(
      0,
      StudyNote(
        id: 'note-${_nextId++}',
        book: book,
        chapter: chapter,
        verse: verse,
        noteText: noteText,
        createdAt: DateTime.now(),
      ),
    );
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteNote(String id) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    notes.removeWhere((n) => n.id == id);
    return const Result.success(null);
  }
}
