import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/study_note_repository_impl.dart';
import '../../domain/entities/study_note.dart';

part 'study_note_provider.g.dart';

@riverpod
Future<List<StudyNote>> myStudyNotes(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(studyNoteRepositoryProvider);
  final result = await repository.getMyNotes(userId: userId);
  return result.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<List<StudyNote>> notesForLesson(Ref ref, String lessonId) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(studyNoteRepositoryProvider);
  final result = await repository.getNotesForLesson(
    userId: userId,
    lessonId: lessonId,
  );
  return result.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<List<StudyNote>> notesForVerse(
  Ref ref,
  String book,
  int chapter,
  int verse,
) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(studyNoteRepositoryProvider);
  final result = await repository.getNotesForVerse(
    userId: userId,
    book: book,
    chapter: chapter,
    verse: verse,
  );
  return result.fold((failure) => throw failure, (data) => data);
}

/// Imperative create/delete, driving `StudyNoteEditorSheet`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.
@riverpod
class StudyNoteFormViewModel extends _$StudyNoteFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> addLessonNote({
    required String lessonId,
    required String noteText,
  }) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(studyNoteRepositoryProvider);
    final result = await repository.createLessonNote(
      userId: userId,
      lessonId: lessonId,
      noteText: noteText,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    ref
      ..invalidate(notesForLessonProvider(lessonId))
      ..invalidate(myStudyNotesProvider);
  }

  Future<void> addVerseNote({
    required String book,
    required int chapter,
    required int verse,
    required String noteText,
  }) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(studyNoteRepositoryProvider);
    final result = await repository.createVerseNote(
      userId: userId,
      book: book,
      chapter: chapter,
      verse: verse,
      noteText: noteText,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    ref
      ..invalidate(notesForVerseProvider(book, chapter, verse))
      ..invalidate(myStudyNotesProvider);
  }

  Future<void> deleteNote(StudyNote note) async {
    state = const AsyncLoading();
    final repository = ref.read(studyNoteRepositoryProvider);
    final result = await repository.deleteNote(note.id);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (note.lessonId != null) {
      ref.invalidate(notesForLessonProvider(note.lessonId!));
    }
    if (note.book != null && note.chapter != null && note.verse != null) {
      ref.invalidate(
        notesForVerseProvider(note.book!, note.chapter!, note.verse!),
      );
    }
    ref.invalidate(myStudyNotesProvider);
  }
}
