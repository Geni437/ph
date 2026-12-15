import 'package:freezed_annotation/freezed_annotation.dart';

import 'church_event.dart';

part 'event_attendee.freezed.dart';

/// One member's answer to an event, as staff see it.
@freezed
sealed class EventAttendee with _$EventAttendee {
  const factory EventAttendee({
    required String rsvpId,
    required String userId,
    required String name,
    required RsvpStatus status,
    required DateTime answeredAt,
    String? email,
    String? phone,
    @Default(0) int guestCount,
    @Default(false) bool attended,
  }) = _EventAttendee;
}
