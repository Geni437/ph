import '../../../../core/error/result.dart';
import '../entities/highlight_color.dart';
import '../entities/verse_highlight.dart';

/// Domain-owned contract for a member's verse highlights.
abstract class VerseHighlightRepository {
  Future<Result<List<VerseHighlight>>> getHighlights({
    required String userId,
    required String book,
    required int chapter,
  });

  /// Upserts (create or replace-color) the highlight for one verse.
  Future<Result<void>> setHighlight({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required HighlightColor color,
  });

  Future<Result<void>> removeHighlight({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  });
}
