import 'package:freezed_annotation/freezed_annotation.dart';

import 'highlight_color.dart';

part 'verse_highlight.freezed.dart';

/// A verse the member has highlighted — keyed by normalized `book`/
/// `chapter`/`verse` (not a raw citation string) so the same verse
/// highlighted from Bible Study's Scripture step and from the standalone
/// Bible reader resolve to the same row.
@freezed
sealed class VerseHighlight with _$VerseHighlight {
  const factory VerseHighlight({
    required String id,
    required String book,
    required int chapter,
    required int verse,
    required HighlightColor color,
  }) = _VerseHighlight;
}
