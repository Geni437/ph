import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/scripture_passage.dart';
import 'package:kingdom_platform/features/bible_study/domain/repositories/scripture_repository.dart';

/// Hand-written test double — returns a distinct passage per reference
/// so a test can tell which citation is currently on screen.
class FakeScriptureRepository implements ScriptureRepository {
  FakeScriptureRepository({this.failureToReturn});

  Failure? failureToReturn;
  final List<String> requestedReferences = [];

  @override
  Future<Result<ScripturePassage>> getPassage(String reference) async {
    requestedReferences.add(reference);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      ScripturePassage(
        reference: reference,
        translationName: 'WEB',
        verses: [ScriptureVerse(number: 1, text: 'Text for $reference.')],
      ),
    );
  }

  @override
  Future<Result<ScripturePassage>> getChapter(String book, int chapter) async {
    final String reference = '$book $chapter';
    requestedReferences.add(reference);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      ScripturePassage(
        reference: reference,
        translationName: 'WEB',
        verses: [
          ScriptureVerse(number: 1, text: 'Text for $reference verse 1.'),
          ScriptureVerse(number: 2, text: 'Text for $reference verse 2.'),
        ],
      ),
    );
  }
}
