import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/events/domain/entities/event.dart';
import 'package:kingdom_platform/features/events/domain/entities/event_category.dart';
import 'package:kingdom_platform/features/events/domain/entities/event_rsvp.dart';
import 'package:kingdom_platform/features/events/domain/repositories/events_repository.dart';

const EventCategory testEventCategory = EventCategory(
  id: 'c1',
  name: 'Youth',
);

final Event testEvent = Event(
  id: 'e1',
  title: 'Youth Night',
  startsAt: DateTime(2026, 9, 1, 18, 30),
  location: 'Youth Center',
  categoryId: testEventCategory.id,
  categoryName: testEventCategory.name,
);

final Event testEvent2 = Event(
  id: 'e2',
  title: 'Community Potluck',
  startsAt: DateTime(2026, 9, 5, 17),
  location: 'Fellowship Hall',
);

/// Hand-written test double — same pattern as `FakeLiveChurchRepository`.
class FakeEventsRepository implements EventsRepository {
  FakeEventsRepository({this.failureToReturn});

  Failure? failureToReturn;
  final Map<String, EventRsvp> rsvps = {};
  ({String? id, Map<String, dynamic> data})? lastSaveArgs;
  String? lastDeletedEventId;

  @override
  Future<Result<List<Event>>> getEvents() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testEvent, testEvent2]);
  }

  @override
  Future<Result<Event>> getEvent(String eventId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(testEvent);
  }

  @override
  Future<Result<List<EventCategory>>> getEventCategories() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testEventCategory]);
  }

  @override
  Future<Result<EventRsvp?>> getMyRsvp({
    required String userId,
    required String eventId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(rsvps[eventId]);
  }

  @override
  Future<Result<List<Event>>> getMyUpcomingEvents(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    final goingIds = rsvps.entries
        .where((entry) => entry.value.status == RsvpStatus.going)
        .map((entry) => entry.key)
        .toSet();
    return Result.success(
      [testEvent, testEvent2].where((e) => goingIds.contains(e.id)).toList(),
    );
  }

  @override
  Future<Result<void>> setRsvp({
    required String userId,
    required String eventId,
    required RsvpStatus status,
    required int guestCount,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    rsvps[eventId] = EventRsvp(
      eventId: eventId,
      status: status,
      guestCount: guestCount,
    );
    return const Result.success(null);
  }

  @override
  Future<Result<List<Event>>> getAllEvents() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testEvent, testEvent2]);
  }

  @override
  Future<Result<void>> createEvent(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateEvent(
    String eventId,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: eventId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteEvent(String eventId) async {
    lastDeletedEventId = eventId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
