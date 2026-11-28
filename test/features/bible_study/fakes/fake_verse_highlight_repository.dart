import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/highlight_color.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/verse_highlight.dart';
import 'package:kingdom_platform/features/bible_study/domain/repositories/verse_highlight_repository.dart';

/// Hand-written test double — keeps highlights in-memory so a test can
/// assert both the returned list and what was written.
class FakeVerseHighlightRepository implements VerseHighlightRepository {
  FakeVerseHighlightRepository({this.failureToReturn});

  Failure? failureToReturn;
  final List<VerseHighlight> highlights = [];

  @override
  Future<Result<List<VerseHighlight>>> getHighlights({
    required String userId,
    required String book,
    required int chapter,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      highlights
          .where((h) => h.book == book && h.chapter == chapter)
          .toList(),
    );
  }

  @override
  Future<Result<void>> setHighlight({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required HighlightColor color,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    highlights.removeWhere(
      (h) => h.book == book && h.chapter == chapter && h.verse == verse,
    );
    highlights.add(
      VerseHighlight(
        id: '$book-$chapter-$verse',
        book: book,
        chapter: chapter,
        verse: verse,
        color: color,
      ),
    );
    return const Result.success(null);
  }

  @override
  Future<Result<void>> removeHighlight({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    highlights.removeWhere(
      (h) => h.book == book && h.chapter == chapter && h.verse == verse,
    );
    return const Result.success(null);
  }
}
