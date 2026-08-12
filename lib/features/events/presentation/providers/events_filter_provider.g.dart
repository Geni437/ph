// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_filter_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EventsFilter)
final eventsFilterProvider = EventsFilterProvider._();

final class EventsFilterProvider
    extends $NotifierProvider<EventsFilter, EventsFilterState> {
  EventsFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventsFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventsFilterHash();

  @$internal
  @override
  EventsFilter create() => EventsFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EventsFilterState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EventsFilterState>(value),
    );
  }
}

String _$eventsFilterHash() => r'eea0e835f0ba7ff3b03d3f213b2bbfeb49c24b80';

abstract class _$EventsFilter extends $Notifier<EventsFilterState> {
  EventsFilterState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<EventsFilterState, EventsFilterState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EventsFilterState, EventsFilterState>,
              EventsFilterState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Search and category filtering happen client-side over the already
/// fetched [eventsProvider] list — same reasoning `live_church`'s
/// `filteredSermonsProvider` uses, reasonable at this scale and avoiding
/// a server round-trip per keystroke.

@ProviderFor(filteredEvents)
final filteredEventsProvider = FilteredEventsProvider._();

/// Search and category filtering happen client-side over the already
/// fetched [eventsProvider] list — same reasoning `live_church`'s
/// `filteredSermonsProvider` uses, reasonable at this scale and avoiding
/// a server round-trip per keystroke.

final class FilteredEventsProvider
    extends $FunctionalProvider<List<Event>, List<Event>, List<Event>>
    with $Provider<List<Event>> {
  /// Search and category filtering happen client-side over the already
  /// fetched [eventsProvider] list — same reasoning `live_church`'s
  /// `filteredSermonsProvider` uses, reasonable at this scale and avoiding
  /// a server round-trip per keystroke.
  FilteredEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredEventsHash();

  @$internal
  @override
  $ProviderElement<List<Event>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Event> create(Ref ref) {
    return filteredEvents(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Event> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Event>>(value),
    );
  }
}

String _$filteredEventsHash() => r'cce50a5b65e749e466bbffcf636a4fc0e0d9dfcf';
