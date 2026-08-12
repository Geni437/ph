// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_rsvp_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user's own RSVP for one event — null if they haven't
/// responded yet. Family-keyed by `eventId` since a screen may show
/// several events' RSVP state independently (e.g. a list of event cards).

@ProviderFor(myRsvp)
final myRsvpProvider = MyRsvpFamily._();

/// The signed-in user's own RSVP for one event — null if they haven't
/// responded yet. Family-keyed by `eventId` since a screen may show
/// several events' RSVP state independently (e.g. a list of event cards).

final class MyRsvpProvider
    extends
        $FunctionalProvider<
          AsyncValue<EventRsvp?>,
          EventRsvp?,
          FutureOr<EventRsvp?>
        >
    with $FutureModifier<EventRsvp?>, $FutureProvider<EventRsvp?> {
  /// The signed-in user's own RSVP for one event — null if they haven't
  /// responded yet. Family-keyed by `eventId` since a screen may show
  /// several events' RSVP state independently (e.g. a list of event cards).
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
  $FutureProviderElement<EventRsvp?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<EventRsvp?> create(Ref ref) {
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

String _$myRsvpHash() => r'8a2f7a67eb297c81fc55169c7209c7b6fa0f2a48';

/// The signed-in user's own RSVP for one event — null if they haven't
/// responded yet. Family-keyed by `eventId` since a screen may show
/// several events' RSVP state independently (e.g. a list of event cards).

final class MyRsvpFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<EventRsvp?>, String> {
  MyRsvpFamily._()
    : super(
        retry: null,
        name: r'myRsvpProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in user's own RSVP for one event — null if they haven't
  /// responded yet. Family-keyed by `eventId` since a screen may show
  /// several events' RSVP state independently (e.g. a list of event cards).

  MyRsvpProvider call(String eventId) =>
      MyRsvpProvider._(argument: eventId, from: this);

  @override
  String toString() => r'myRsvpProvider';
}
