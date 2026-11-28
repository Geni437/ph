import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/sermon.dart';
import '../state/sermons_filter_state.dart';
import 'sermons_provider.dart';

part 'sermons_filter_provider.g.dart';

@riverpod
class SermonsFilter extends _$SermonsFilter {
  @override
  SermonsFilterState build() => const SermonsFilterState();

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);

  void setCategory(String? categoryId) =>
      state = state.copyWith(categoryId: categoryId);

  void setTab(SermonsTab tab) => state = state.copyWith(tab: tab);

  void setSortBy(SermonsSortBy sortBy) => state = state.copyWith(sortBy: sortBy);
}

/// Search and category filtering happen client-side over the already
/// fetched [sermonsProvider] list — reasonable at a single church's
/// sermon-library scale, and avoids a server round-trip per keystroke.
@riverpod
List<Sermon> filteredSermons(Ref ref) {
  final sermons = ref.watch(sermonsProvider).value ?? const [];
  final filter = ref.watch(sermonsFilterProvider);

  final query = filter.searchQuery.trim().toLowerCase();

  final List<Sermon> filtered = sermons.where((sermon) {
    if (filter.tab == SermonsTab.podcasts && !sermon.hasAudio) return false;
    if (filter.categoryId != null && sermon.categoryId != filter.categoryId) {
      return false;
    }
    if (query.isEmpty) return true;
    return sermon.title.toLowerCase().contains(query) ||
        (sermon.speaker?.toLowerCase().contains(query) ?? false) ||
        (sermon.series?.toLowerCase().contains(query) ?? false);
  }).toList();

  if (filter.sortBy == SermonsSortBy.mostPopular) {
    filtered.sort((a, b) => b.viewCount.compareTo(a.viewCount));
  } else {
    filtered.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  }
  return filtered;
}
