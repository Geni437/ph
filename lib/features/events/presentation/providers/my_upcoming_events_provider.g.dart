// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_upcoming_events_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myUpcomingEvents)
final myUpcomingEventsProvider = MyUpcomingEventsProvider._();

final class MyUpcomingEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Event>>,
          List<Event>,
          FutureOr<List<Event>>
        >
    with $FutureModifier<List<Event>>, $FutureProvider<List<Event>> {
  MyUpcomingEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myUpcomingEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myUpcomingEventsHash();

  @$internal
  @override
  $FutureProviderElement<List<Event>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Event>> create(Ref ref) {
    return myUpcomingEvents(ref);
  }
}

String _$myUpcomingEventsHash() => r'9dda44789d155678b745eacdb2689e99aa4499f8';
