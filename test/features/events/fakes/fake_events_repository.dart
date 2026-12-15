import 'dart:async';

import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/events/domain/entities/church_event.dart';
import 'package:kingdom_platform/features/events/domain/entities/event_attendee.dart';
import 'package:kingdom_platform/features/events/domain/repositories/events_repository.dart';

/// Records what screens ask for as short strings and returns what the test
/// set up.
class FakeEventsRepository implements EventsRepository {
  List<ChurchEvent> events = [];
  List<ChurchEvent> all = [];
  Map<String, MyRsvp> answers = {};
  Map<String, List<EventAttendee>> attendeesByEvent = {};
  Failure? saveFailure;
  Completer<void>? rsvpGate;
  final List<String> calls = [];

  @override
  Future<Result<List<ChurchEvent>>> upcoming({DateTime? now}) async => Result.success(events);

  @override
  Future<Result<ChurchEvent?>> event(String id) async =>
      Result.success([...events, ...all].where((e) => e.id == id).firstOrNull);

  @override
  Future<Result<MyRsvp?>> myRsvp(String eventId, String userId) async => Result.success(answers[eventId]);

  @override
  Future<Result<List<ChurchEvent>>> myGoing(String userId, {DateTime? now}) async => Result.success([
    for (final e in events)
      if (answers[e.id]?.status == RsvpStatus.going) e,
  ]);

  @override
  Future<Result<void>> setRsvp(String eventId, String userId, RsvpStatus status, int guests) async {
    final int kept = status == RsvpStatus.going ? guests.clamp(0, maxEventGuests) : 0;
    calls.add('rsvp:$eventId:${status.dbValue}:$kept');
    await rsvpGate?.future;
    answers[eventId] = MyRsvp(eventId: eventId, status: status, guestCount: kept);
    return const Result.success(null);
  }

  @override
  Future<Result<List<ChurchEvent>>> allEvents() async => Result.success(all);

  @override
  Future<Result<void>> saveEvent(EventDraft draft) async {
    calls.add('save:${draft.title.trim()}:pub=${draft.isPublished}');
    final Failure? failure = saveFailure;
    return failure == null ? const Result.success(null) : Result.failure(failure);
  }

  @override
  Future<Result<void>> deleteEvent(String id) async {
    calls.add('delete:$id');
    return const Result.success(null);
  }

  @override
  Future<Result<void>> setPublished(String id, {required bool published}) async {
    calls.add('publish:$id:$published');
    return const Result.success(null);
  }

  @override
  Future<Result<List<EventAttendee>>> attendees(String eventId) async =>
      Result.success(attendeesByEvent[eventId] ?? const []);

  @override
  Future<Result<void>> setAttended(String rsvpId, {required bool attended}) async {
    calls.add('came:$rsvpId:$attended');
    return const Result.success(null);
  }
}
