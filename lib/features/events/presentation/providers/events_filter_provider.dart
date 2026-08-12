import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/event.dart';
import '../state/events_filter_state.dart';
import 'events_provider.dart';

part 'events_filter_provider.g.dart';

@riverpod
class EventsFilter extends _$EventsFilter {
  @override
  EventsFilterState build() => const EventsFilterState();

  void setSearchQuery(String query) =>
      state = state.copyWith(searchQuery: query);

  void setCategory(String? categoryId) =>
      state = state.copyWith(categoryId: categoryId);
}

/// Search and category filtering happen client-side over the already
/// fetched [eventsProvider] list — same reasoning `live_church`'s
/// `filteredSermonsProvider` uses, reasonable at this scale and avoiding
/// a server round-trip per keystroke.
@riverpod
List<Event> filteredEvents(Ref ref) {
  final events = ref.watch(eventsProvider).value ?? const [];
  final filter = ref.watch(eventsFilterProvider);

  final query = filter.searchQuery.trim().toLowerCase();

  return events.where((event) {
    if (filter.categoryId != null && event.categoryId != filter.categoryId) {
      return false;
    }
    if (query.isEmpty) return true;
    return event.title.toLowerCase().contains(query) ||
        (event.location?.toLowerCase().contains(query) ?? false);
  }).toList();
}
