// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_events_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every event regardless of date — `EventsRepository.getEvents()` only
/// returns *upcoming* ones for the member feed, so the admin list uses
/// the dedicated `getAllEvents()` instead.

@ProviderFor(adminEvents)
final adminEventsProvider = AdminEventsProvider._();

/// Every event regardless of date — `EventsRepository.getEvents()` only
/// returns *upcoming* ones for the member feed, so the admin list uses
/// the dedicated `getAllEvents()` instead.

final class AdminEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Event>>,
          List<Event>,
          FutureOr<List<Event>>
        >
    with $FutureModifier<List<Event>>, $FutureProvider<List<Event>> {
  /// Every event regardless of date — `EventsRepository.getEvents()` only
  /// returns *upcoming* ones for the member feed, so the admin list uses
  /// the dedicated `getAllEvents()` instead.
  AdminEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminEventsHash();

  @$internal
  @override
  $FutureProviderElement<List<Event>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Event>> create(Ref ref) {
    return adminEvents(ref);
  }
}

String _$adminEventsHash() => r'bd51ded0bdc4a0ff5a6d6f3d77645a34b106d01a';

@ProviderFor(adminEventCategories)
final adminEventCategoriesProvider = AdminEventCategoriesProvider._();

final class AdminEventCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<EventCategory>>,
          List<EventCategory>,
          FutureOr<List<EventCategory>>
        >
    with
        $FutureModifier<List<EventCategory>>,
        $FutureProvider<List<EventCategory>> {
  AdminEventCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminEventCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminEventCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<EventCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<EventCategory>> create(Ref ref) {
    return adminEventCategories(ref);
  }
}

String _$adminEventCategoriesHash() =>
    r'dd97447ab16a923e62fd22fe3dac13c97a4fd071';
