import 'package:freezed_annotation/freezed_annotation.dart';

part 'scripture_passage.freezed.dart';

@freezed
sealed class ScriptureVerse with _$ScriptureVerse {
  const factory ScriptureVerse({required int number, required String text}) =
      _ScriptureVerse;
}

/// A fetched passage of real scripture text — verse by verse, not just
/// a reference string. `BibleStudyLesson.scriptureReference` only ever
/// held a citation like "Matthew 7"; this is what the Scripture step
/// of a day's devotional actually renders, per the 2026-08-17
/// design-token handoff.
@freezed
sealed class ScripturePassage with _$ScripturePassage {
  const factory ScripturePassage({
    required String reference,
    required String translationName,
    required List<ScriptureVerse> verses,
  }) = _ScripturePassage;
}
