import '../../../../core/error/result.dart';
import '../entities/event.dart';
import '../entities/event_category.dart';
import '../entities/event_rsvp.dart';

/// One repository — every method here is "read/write one Supabase table
/// for events/RSVPs," with no external service involved (unlike
/// `GivingRepository`'s split with `GivingPaymentService`), the same
/// shape `ChurchHubRepository` originally used.
abstract class EventsRepository {
  /// Upcoming events, soonest first.
  Future<Result<List<Event>>> getEvents();

  Future<Result<Event>> getEvent(String eventId);

  Future<Result<List<EventCategory>>> getEventCategories();

  /// Null if the signed-in user hasn't RSVP'd to this event yet.
  Future<Result<EventRsvp?>> getMyRsvp({
    required String userId,
    required String eventId,
  });

  /// Upcoming events the signed-in user has RSVP'd `going` to.
  Future<Result<List<Event>>> getMyUpcomingEvents(String userId);

  /// Upserts on `(event_id, user_id)` — changing your mind updates the
  /// row rather than deleting it, so a "not going" response is still a
  /// real, queryable answer.
  Future<Result<void>> setRsvp({
    required String userId,
    required String eventId,
    required RsvpStatus status,
    required int guestCount,
  });

  /// Admin authoring — every event regardless of date, unlike [getEvents].
  Future<Result<List<Event>>> getAllEvents();

  Future<Result<void>> createEvent(Map<String, dynamic> data);

  Future<Result<void>> updateEvent(String eventId, Map<String, dynamic> data);

  Future<Result<void>> deleteEvent(String eventId);
}
