import '../../../features/events/domain/entities/church_event.dart';
import '../../../features/events/domain/entities/event_attendee.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _stamp(DateTime t) => '${t.year}-${_two(t.month)}-${_two(t.day)} ${_two(t.hour)}:${_two(t.minute)}';

/// Phone numbers such as +264 81 123 4567 are harmless and stay as typed.
final RegExp _plainNumber = RegExp(r'^[+-]?[\d\s()-]+$');

/// Quotes a cell. Text a member typed that starts like a formula gets a
/// leading apostrophe, so Excel shows it instead of running it.
String _cell(String value) {
  final bool formulaLike = value.isNotEmpty && '=+-@\t\r'.contains(value[0]) && !_plainNumber.hasMatch(value);
  final String safe = formulaLike ? "'$value" : value;
  return '"${safe.replaceAll('"', '""')}"';
}

/// The attendee list as a CSV staff can open in Excel: a UTF-8 marker so
/// accented names show correctly, every cell quoted, Windows line endings.
String attendeesCsv(List<EventAttendee> attendees) {
  final StringBuffer out = StringBuffer('\uFEFF')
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
