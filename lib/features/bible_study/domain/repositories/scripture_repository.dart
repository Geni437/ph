import '../../../../core/error/result.dart';
import '../entities/scripture_passage.dart';

abstract class ScriptureRepository {
  /// [reference] is whatever an admin typed into a lesson's "Scripture
  /// reference" field (e.g. "Matthew 7", "John 3:16-17"). If it holds
  /// more than one citation separated by `;`, only the first is
  /// fetched — the public API this hits resolves one reference per
  /// call.
  Future<Result<ScripturePassage>> getPassage(String reference);

  /// The standalone Bible reader's own fetch — a full chapter by book
  /// name and chapter number, kept separate from [getPassage] so the
  /// admin-citation lookup flow's caching/error semantics never couple
  /// to the reader's.
  Future<Result<ScripturePassage>> getChapter(String book, int chapter);
}
