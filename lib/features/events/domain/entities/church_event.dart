import 'package:freezed_annotation/freezed_annotation.dart';

part 'church_event.freezed.dart';

/// A member's answer to an event.
enum RsvpStatus {
  going('going', 'Going'),
  notGoing('not_going', "Can't go")
  ;

  const RsvpStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static RsvpStatus fromDb(String? value) => value == 'going' ? going : notGoing;
}

/// Most guests one member can bring.
const int maxEventGuests = 10;

/// How long an event without an end time is treated as running.
const Duration defaultEventLength = Duration(hours: 3);

/// A church event as members and staff see it.
@freezed
sealed class ChurchEvent with _$ChurchEvent {
  const ChurchEvent._();

  const factory ChurchEvent({
    required String id,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    String? description,
    String? location,
    String? address,
    String? mapUrl,
    String? imageUrl,
    @Default(true) bool isPublished,
    @Default(0) int goingCount,
    @Default(0) int guestCount,
    // Staff only (the admin list counts every answer).
    @Default(0) int notGoingCount,
    @Default(0) int cameCount,
  }) = _ChurchEvent;

  /// People coming: members who said Going plus the guests they bring.
  int get peopleGoing => goingCount + guestCount;

  DateTime get endsOrDefault => endsAt ?? startsAt.add(defaultEventLength);

  bool hasEnded(DateTime now) => endsOrDefault.isBefore(now);

  /// The place line members read: the place name, else the address.
  String? get place {
    final String? name = location?.trim();
    if (name != null && name.isNotEmpty) return name;
    final String? street = address?.trim();
    return street == null || street.isEmpty ? null : street;
  }
}

/// The signed-in member's own answer to one event.
@freezed
sealed class MyRsvp with _$MyRsvp {
  const factory MyRsvp({
    required String eventId,
    required RsvpStatus status,
    @Default(0) int guestCount,
  }) = _MyRsvp;
}

/// What staff fill in to create or edit an event.
class EventDraft {
  const EventDraft({
    required this.title,
    required this.startsAt,
    this.id,
    this.endsAt,
    this.description,
    this.location,
    this.address,
    this.mapUrl,
    this.imageUrl,
    this.isPublished = false,
  });

  factory EventDraft.fromEvent(ChurchEvent e) => EventDraft(
    id: e.id,
    title: e.title,
    startsAt: e.startsAt,
    endsAt: e.endsAt,
    description: e.description,
    location: e.location,
    address: e.address,
    mapUrl: e.mapUrl,
    imageUrl: e.imageUrl,
    isPublished: e.isPublished,
  );

  final String? id;
  final String title;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String? description;
  final String? location;
  final String? address;
  final String? mapUrl;
  final String? imageUrl;
  final bool isPublished;
}

bool isWebLink(String value) => RegExp(r'^https?://', caseSensitive: false).hasMatch(value.trim());

/// Where "Get directions" goes: the map link when it is a web link, else a
/// Google Maps search for the address, else for the place name. Null when
/// the event has no place at all.
Uri? directionsUri(ChurchEvent e) {
  final String? link = e.mapUrl?.trim();
  if (link != null && link.isNotEmpty && isWebLink(link)) return Uri.tryParse(link);
  for (final String? candidate in [e.address, e.location]) {
    final String? query = candidate?.trim();
    if (query != null && query.isNotEmpty) {
      return Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query});
    }
  }
  return null;
}
