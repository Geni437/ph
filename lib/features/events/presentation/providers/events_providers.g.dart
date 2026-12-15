// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Published events that haven't ended, soonest first.

@ProviderFor(upcomingEvents)
final upcomingEventsProvider = UpcomingEventsProvider._();

/// Published events that haven't ended, soonest first.

final class UpcomingEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChurchEvent>>,
          List<ChurchEvent>,
          FutureOr<List<ChurchEvent>>
        >
    with
        $FutureModifier<List<ChurchEvent>>,
        $FutureProvider<List<ChurchEvent>> {
  /// Published events that haven't ended, soonest first.
  UpcomingEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'upcomingEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$upcomingEventsHash();

  @$internal
  @override
  $FutureProviderElement<List<ChurchEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChurchEvent>> create(Ref ref) {
    return upcomingEvents(ref);
  }
}

String _$upcomingEventsHash() => r'b392fcc72797cb7436c168296f0c1f9497790528';

/// One event with its going count (null when it was unpublished or deleted).

@ProviderFor(eventDetail)
final eventDetailProvider = EventDetailFamily._();

/// One event with its going count (null when it was unpublished or deleted).

final class EventDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChurchEvent?>,
          ChurchEvent?,
          FutureOr<ChurchEvent?>
        >
    with $FutureModifier<ChurchEvent?>, $FutureProvider<ChurchEvent?> {
  /// One event with its going count (null when it was unpublished or deleted).
  EventDetailProvider._({
    required EventDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'eventDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventDetailHash();

  @override
  String toString() {
    return r'eventDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ChurchEvent?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChurchEvent?> create(Ref ref) {
    final argument = this.argument as String;
    return eventDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EventDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventDetailHash() => r'917be36ef405d96582a2cc2972b84bb5466048b6';

/// One event with its going count (null when it was unpublished or deleted).

final class EventDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ChurchEvent?>, String> {
  EventDetailFamily._()
    : super(
        retry: null,
        name: r'eventDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One event with its going count (null when it was unpublished or deleted).

  EventDetailProvider call(String eventId) =>
      EventDetailProvider._(argument: eventId, from: this);

  @override
  String toString() => r'eventDetailProvider';
}

/// The signed-in member's answer to one event; null when signed out or
/// not answered yet.

@ProviderFor(myRsvp)
final myRsvpProvider = MyRsvpFamily._();

/// The signed-in member's answer to one event; null when signed out or
/// not answered yet.

final class MyRsvpProvider
    extends $FunctionalProvider<AsyncValue<MyRsvp?>, MyRsvp?, FutureOr<MyRsvp?>>
    with $FutureModifier<MyRsvp?>, $FutureProvider<MyRsvp?> {
  /// The signed-in member's answer to one event; null when signed out or
  /// not answered yet.
  MyRsvpProvider._({
    required MyRsvpFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myRsvpProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myRsvpHash();

  @override
  String toString() {
    return r'myRsvpProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MyRsvp?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<MyRsvp?> create(Ref ref) {
    final argument = this.argument as String;
    return myRsvp(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyRsvpProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myRsvpHash() => r'735e35872d413b47265a77c8a60875e18e6d5b11';

/// The signed-in member's answer to one event; null when signed out or
/// not answered yet.

final class MyRsvpFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MyRsvp?>, String> {
  MyRsvpFamily._()
    : super(
        retry: null,
        name: r'myRsvpProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in member's answer to one event; null when signed out or
  /// not answered yet.

  MyRsvpProvider call(String eventId) =>
      MyRsvpProvider._(argument: eventId, from: this);

  @override
  String toString() => r'myRsvpProvider';
}

/// Upcoming events the member is going to; empty when signed out.

@ProviderFor(myGoingEvents)
final myGoingEventsProvider = MyGoingEventsProvider._();

/// Upcoming events the member is going to; empty when signed out.

final class MyGoingEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChurchEvent>>,
          List<ChurchEvent>,
          FutureOr<List<ChurchEvent>>
        >
    with
        $FutureModifier<List<ChurchEvent>>,
        $FutureProvider<List<ChurchEvent>> {
  /// Upcoming events the member is going to; empty when signed out.
  MyGoingEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myGoingEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myGoingEventsHash();

  @$internal
  @override
  $FutureProviderElement<List<ChurchEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChurchEvent>> create(Ref ref) {
    return myGoingEvents(ref);
  }
}

String _$myGoingEventsHash() => r'b5132eb7efda7b8454aac15b32ec16d2dc0d6d6b';

/// Every event, drafts included, with all counts — the admin Events page.

@ProviderFor(adminEvents)
final adminEventsProvider = AdminEventsProvider._();

/// Every event, drafts included, with all counts — the admin Events page.

final class AdminEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChurchEvent>>,
          List<ChurchEvent>,
          FutureOr<List<ChurchEvent>>
        >
    with
        $FutureModifier<List<ChurchEvent>>,
        $FutureProvider<List<ChurchEvent>> {
  /// Every event, drafts included, with all counts — the admin Events page.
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
  $FutureProviderElement<List<ChurchEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChurchEvent>> create(Ref ref) {
    return adminEvents(ref);
  }
}

String _$adminEventsHash() => r'ae89a9e51b7d31d03952a189b262c59d6b91ed86';

/// Who answered one event — the admin detail panel.

@ProviderFor(eventAttendees)
final eventAttendeesProvider = EventAttendeesFamily._();

/// Who answered one event — the admin detail panel.

final class EventAttendeesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<EventAttendee>>,
          List<EventAttendee>,
          FutureOr<List<EventAttendee>>
        >
    with
        $FutureModifier<List<EventAttendee>>,
        $FutureProvider<List<EventAttendee>> {
  /// Who answered one event — the admin detail panel.
  EventAttendeesProvider._({
    required EventAttendeesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'eventAttendeesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventAttendeesHash();

  @override
  String toString() {
    return r'eventAttendeesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<EventAttendee>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<EventAttendee>> create(Ref ref) {
    final argument = this.argument as String;
    return eventAttendees(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EventAttendeesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventAttendeesHash() => r'03550e55a1806c6741eacd97c9abd1c8832404b5';

/// Who answered one event — the admin detail panel.

final class EventAttendeesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<EventAttendee>>, String> {
  EventAttendeesFamily._()
    : super(
        retry: null,
        name: r'eventAttendeesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Who answered one event — the admin detail panel.

  EventAttendeesProvider call(String eventId) =>
      EventAttendeesProvider._(argument: eventId, from: this);

  @override
  String toString() => r'eventAttendeesProvider';
}
