import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/bookmarked_sermons_provider.dart';

/// Reflects whether [sermonId] appears in the signed-in user's bookmarks —
/// `bookmarkedSermonsProvider`'s list is the single source of truth, not a
/// separate per-sermon bookmarked flag.
class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({required this.sermonId, super.key});

  final String sermonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarkedSermonsProvider);
    final bool isBookmarked =
        bookmarksAsync.value?.any((sermon) => sermon.id == sermonId) ?? false;
    final bool isToggling = ref.watch(
      bookmarkToggleProvider.select((state) => state.isLoading),
    );
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: isBookmarked ? 'Remove bookmark' : 'Add bookmark',
      icon: isToggling
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isBookmarked ? scheme.primary : null,
            ),
      onPressed: isToggling
          ? null
          : () => ref
                .read(bookmarkToggleProvider.notifier)
                .toggle(sermonId: sermonId, isBookmarked: isBookmarked),
    );
  }
}
