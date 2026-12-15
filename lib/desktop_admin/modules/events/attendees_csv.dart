import '../../../features/events/domain/entities/church_event.dart';
import '../../../features/events/domain/entities/event_attendee.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _stamp(DateTime t) => '${t.year}-${_two(t.month)}-${_two(t.day)} ${_two(t.hour)}:${_two(t.minute)}';

String _cell(String value) => '"${value.replaceAll('"', '""')}"';

/// The attendee list as a CSV staff can open in Excel: every cell quoted,
/// Windows line endings.
String attendeesCsv(List<EventAttendee> attendees) {
  final StringBuffer out = StringBuffer()
    ..write(['Name', 'Email', 'Phone', 'Response', 'Guests', 'Came', 'Answered'].map(_cell).join(','))
    ..write('\r\n');
  for (final EventAttendee a in attendees) {
    out
      ..write(
        [
          a.name,
          a.email ?? '',
          a.phone ?? '',
          a.status == RsvpStatus.going ? 'Going' : "Can't go",
          '${a.guestCount}',
          if (a.attended) 'Yes' else 'No',
          _stamp(a.answeredAt),
        ].map(_cell).join(','),
      )
      ..write('\r\n');
  }
  return out.toString();
}
