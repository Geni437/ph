import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/ministry.dart';
import '../state/ministries_filter_state.dart';
import 'ministries_provider.dart';

part 'ministries_filter_provider.g.dart';

@riverpod
class MinistriesFilter extends _$MinistriesFilter {
  @override
  MinistriesFilterState build() => const MinistriesFilterState();

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);

  void setCategory(String? categoryId) =>
      state = state.copyWith(categoryId: categoryId);
}

/// Search and category filtering happen client-side over the already
/// fetched [ministriesProvider] list — same reasoning `events`'
/// `filteredEventsProvider` uses.
@riverpod
List<Ministry> filteredMinistries(Ref ref) {
  final ministries = ref.watch(ministriesProvider).value ?? const [];
  final filter = ref.watch(ministriesFilterProvider);

  final query = filter.searchQuery.trim().toLowerCase();

  return ministries.where((ministry) {
    if (filter.categoryId != null && ministry.categoryId != filter.categoryId) {
      return false;
    }
    if (query.isEmpty) return true;
    return ministry.name.toLowerCase().contains(query) ||
        (ministry.location?.toLowerCase().contains(query) ?? false);
  }).toList();
}
