import '../../../../core/error/result.dart';
import '../entities/church_event.dart';
import '../entities/event_attendee.dart';

abstract class EventsRepository {
  /// Published events that haven't ended, soonest first, with going counts.
  Future<Result<List<ChurchEvent>>> upcoming({DateTime? now});

  /// One published event with its counts (null data when not found).
  Future<Result<ChurchEvent?>> event(String id);

  Future<Result<MyRsvp?>> myRsvp(String eventId, String userId);

  /// Upcoming events the member said they are going to.
  Future<Result<List<ChurchEvent>>> myGoing(String userId, {DateTime? now});

  /// Going or Can't go; Can't go always means 0 guests; guests stay 0–10.
  Future<Result<void>> setRsvp(String eventId, String userId, RsvpStatus status, int guests);

  // Staff
  Future<Result<List<ChurchEvent>>> allEvents();
  Future<Result<void>> saveEvent(EventDraft draft);
  Future<Result<void>> deleteEvent(String id);
  Future<Result<void>> setPublished(String id, {required bool published});
  Future<Result<List<EventAttendee>>> attendees(String eventId);
  Future<Result<void>> setAttended(String rsvpId, {required bool attended});
}
