import 'package:freezed_annotation/freezed_annotation.dart';

part 'events_filter_state.freezed.dart';

@freezed
sealed class EventsFilterState with _$EventsFilterState {
  const factory EventsFilterState({
    @Default('') String searchQuery,
    String? categoryId,
  }) = _EventsFilterState;
}
