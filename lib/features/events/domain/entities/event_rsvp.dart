import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_rsvp.freezed.dart';

enum RsvpStatus {
  going,
  notGoing;

  static RsvpStatus fromRaw(String raw) => switch (raw) {
    'going' => RsvpStatus.going,
    _ => RsvpStatus.notGoing,
  };

  String get raw => switch (this) {
    RsvpStatus.going => 'going',
    RsvpStatus.notGoing => 'not_going',
  };
}

/// The signed-in member's own RSVP for one event. Never written directly
/// by the client for anyone else — `event_rsvps`' RLS policy is
/// owner-all, so this always describes "my" response.
@freezed
sealed class EventRsvp with _$EventRsvp {
  const factory EventRsvp({
    required String eventId,
    required RsvpStatus status,
    required int guestCount,
  }) = _EventRsvp;
}
