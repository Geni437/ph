import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/highlight_color.dart';
import '../../domain/entities/verse_highlight.dart';
import '../../domain/repositories/verse_highlight_repository.dart';
import '../datasources/verse_highlight_remote_datasource.dart';

part 'verse_highlight_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class VerseHighlightRepositoryImpl implements VerseHighlightRepository {
  VerseHighlightRepositoryImpl(this._dataSource, this._db);

  final VerseHighlightRemoteDataSource? _dataSource;
  final AppDatabase _db;

  @override
  Future<Result<List<VerseHighlight>>> getHighlights({
    required String userId,
    required String book,
    required int chapter,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getHighlightRows(
        userId: userId,
        book: book,
        chapter: chapter,
      );
      return Result.success(rows.map(_highlightFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> setHighlight({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required HighlightColor color,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.upsertHighlightRow(
        userId: userId,
        book: book,
        chapter: chapter,
        verse: verse,
        color: color.raw,
      );
      return const Result.success(null);
    } on Object catch (e) {
      final Failure failure = ExceptionMapper.toFailure(e);
      if (failure is NetworkFailure) {
        // Offline (or an unreachable API) — queue the write for
        // `VerseHighlightSync` to replay once back online, rather than
        // just losing the tap. The UI still surfaces this call's own
        // failure so state settles correctly locally; the *server*
        // write happens later, transparently.
        await _tryEnqueue(
          entityId: '$book-$chapter-$verse',
          operation: 'set',
          payload: {
            'userId': userId,
            'book': book,
            'chapter': chapter,
            'verse': verse,
            'color': color.raw,
          },
          userId: userId,
        );
      }
      return Result.failure(failure);
    }
  }

  @override
  Future<Result<void>> removeHighlight({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteHighlightRow(
        userId: userId,
        book: book,
        chapter: chapter,
        verse: verse,
      );
      return const Result.success(null);
    } on Object catch (e) {
      final Failure failure = ExceptionMapper.toFailure(e);
      if (failure is NetworkFailure) {
        await _tryEnqueue(
          entityId: '$book-$chapter-$verse',
          operation: 'delete',
          payload: {'userId': userId, 'book': book, 'chapter': chapter, 'verse': verse},
          userId: userId,
        );
      }
      return Result.failure(failure);
    }
  }

  /// Best-effort — if the local database can't even be written to (a
  /// real, not merely theoretical, risk on some devices), there's
  /// nothing more to do than drop the queued retry; the original network
  /// failure is still returned to the caller either way.
  Future<void> _tryEnqueue({
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
    required String userId,
  }) async {
    try {
      await _db.enqueueMutation(
        entityType: 'verse_highlight',
        entityId: entityId,
        operation: operation,
        payload: payload,
        userId: userId,
      );
    } on Object {
      // Ignored — see doc comment above.
    }
  }

  VerseHighlight _highlightFromRow(Map<String, dynamic> row) {
    return VerseHighlight(
      id: row['id'] as String,
      book: row['book'] as String,
      chapter: row['chapter'] as int,
      verse: row['verse'] as int,
      color: HighlightColor.fromRaw(row['color'] as String),
    );
  }
}

@riverpod
VerseHighlightRepository verseHighlightRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  final db = ref.watch(appDatabaseProvider);
  return VerseHighlightRepositoryImpl(
    client == null ? null : VerseHighlightRemoteDataSource(client),
    db,
  );
}
