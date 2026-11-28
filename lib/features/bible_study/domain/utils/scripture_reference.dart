/// Normalized book+chapter pair, used to key highlights/notes consistently
/// regardless of whether the citation came from Bible Study's Scripture
/// step (a raw reference string) or the standalone Bible reader (explicit
/// book/chapter navigation).
typedef BookChapter = ({String book, int chapter});

final RegExp _bookChapterPattern = RegExp(
  r'^(.*?)\s+(\d+)(?::\d+(?:-\d+)?)?$',
);

/// Parses a citation like `"John 3:16"`, `"1 Corinthians 13"`, or
/// `"Song of Solomon 2:1-4"` into its book and chapter. Returns null for
/// anything that doesn't end in `<chapter>` or `<chapter>:<verse>` — a
/// bare book name with no chapter, or a malformed admin-entered string.
BookChapter? parseBookAndChapter(String reference) {
  final match = _bookChapterPattern.firstMatch(reference.trim());
  if (match == null) return null;
  final String book = match.group(1)!.trim();
  final int? chapter = int.tryParse(match.group(2)!);
  if (book.isEmpty || chapter == null) return null;
  return (book: book, chapter: chapter);
}
