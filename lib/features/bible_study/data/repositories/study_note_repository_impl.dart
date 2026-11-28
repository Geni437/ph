import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/study_note.dart';
import '../../domain/repositories/study_note_repository.dart';
import '../datasources/study_note_remote_datasource.dart';

part 'study_note_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class StudyNoteRepositoryImpl implements StudyNoteRepository {
  StudyNoteRepositoryImpl(this._dataSource);

  final StudyNoteRemoteDataSource? _dataSource;

  @override
  Future<Result<List<StudyNote>>> getMyNotes({required String userId}) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyNoteRows(userId);
      return Result.success(rows.map(_noteFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<StudyNote>>> getNotesForLesson({
    required String userId,
    required String lessonId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getLessonNoteRows(
        userId: userId,
        lessonId: lessonId,
      );
      return Result.success(rows.map(_noteFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<StudyNote>>> getNotesForVerse({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getVerseNoteRows(
        userId: userId,
        book: book,
        chapter: chapter,
        verse: verse,
      );
      return Result.success(rows.map(_noteFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createLessonNote({
    required String userId,
    required String lessonId,
    required String noteText,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertLessonNote(
        userId: userId,
        lessonId: lessonId,
        noteText: noteText,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createVerseNote({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required String noteText,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertVerseNote(
        userId: userId,
        book: book,
        chapter: chapter,
        verse: verse,
        noteText: noteText,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteNote(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteNoteRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  StudyNote _noteFromRow(Map<String, dynamic> row) {
    return StudyNote(
      id: row['id'] as String,
      lessonId: row['lesson_id'] as String?,
      book: row['book'] as String?,
      chapter: row['chapter'] as int?,
      verse: row['verse'] as int?,
      noteText: row['note_text'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

@riverpod
StudyNoteRepository studyNoteRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return StudyNoteRepositoryImpl(
    client == null ? null : StudyNoteRemoteDataSource(client),
  );
}
