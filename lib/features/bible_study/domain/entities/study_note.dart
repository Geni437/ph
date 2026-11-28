import 'package:freezed_annotation/freezed_annotation.dart';

part 'study_note.freezed.dart';

/// A personal note taken while reading a Bible Study lesson, a devotion,
/// or scripture. `lessonId` is set only for a whole-devotion note (no
/// specific verse); a verse note instead sets `book`/`chapter`/`verse`
/// (never `lessonId`, so the same verse note is recognized whether it
/// was taken from Bible Study's Scripture step or the standalone Bible
/// reader — the same normalized keying `VerseHighlight` uses).
@freezed
sealed class StudyNote with _$StudyNote {
  const factory StudyNote({
    required String id,
    required String noteText,
    required DateTime createdAt,
    String? lessonId,
    String? book,
    int? chapter,
    int? verse,
  }) = _StudyNote;
}
