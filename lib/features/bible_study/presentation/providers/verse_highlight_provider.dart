import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/verse_highlight_repository_impl.dart';
import '../../domain/entities/highlight_color.dart';
import '../../domain/entities/verse_highlight.dart';

part 'verse_highlight_provider.g.dart';

@riverpod
Future<List<VerseHighlight>> versesForChapter(
  Ref ref,
  String book,
  int chapter,
) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(verseHighlightRepositoryProvider);
  final result = await repository.getHighlights(
    userId: userId,
    book: book,
    chapter: chapter,
  );
  return result.fold((failure) => throw failure, (data) => data);
}

/// Imperative set/remove, driving `HighlightableVerseText`'s color
/// popover. Same `AsyncValue<void>`-as-in-flight-signal shape as
/// `BookmarkToggle`.
@riverpod
class VerseHighlightToggle extends _$VerseHighlightToggle {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Tapping the currently-set color removes the highlight; tapping a
  /// different color (or highlighting a bare verse) sets/replaces it.
  Future<void> setColor({
    required String book,
    required int chapter,
    required int verse,
    required HighlightColor? currentColor,
    required HighlightColor tappedColor,
  }) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(verseHighlightRepositoryProvider);
    final result = currentColor == tappedColor
        ? await repository.removeHighlight(
            userId: userId,
            book: book,
            chapter: chapter,
            verse: verse,
          )
        : await repository.setHighlight(
            userId: userId,
            book: book,
            chapter: chapter,
            verse: verse,
            color: tappedColor,
          );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    ref.invalidate(versesForChapterProvider(book, chapter));
  }
}
