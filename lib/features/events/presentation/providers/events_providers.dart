import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/church_event.dart';
import '../../domain/entities/event_attendee.dart';

part 'events_providers.g.dart';

T _unwrap<T>(Result<T> result) => switch (result) {
  Success<T>(:final data) => data,
  ResultFailure<T>(:final failure) => throw failure,
};

/// Published events that haven't ended, soonest first.
@riverpod
Future<List<ChurchEvent>> upcomingEvents(Ref ref) async =>
    _unwrap(await ref.watch(eventsRepositoryProvider).upcoming());

/// One event with its going count (null when it was unpublished or deleted).
@riverpod
Future<ChurchEvent?> eventDetail(Ref ref, String eventId) async =>
    _unwrap(await ref.watch(eventsRepositoryProvider).event(eventId));

/// The signed-in member's answer to one event; null when signed out or
/// not answered yet.
@riverpod
Future<MyRsvp?> myRsvp(Ref ref, String eventId) async {
  final String? userId = ref.watch(signedInUserIdProvider);
  if (userId == null) return null;
  return _unwrap(await ref.watch(eventsRepositoryProvider).myRsvp(eventId, userId));
}

/// Upcoming events the member is going to; empty when signed out.
@riverpod
Future<List<ChurchEvent>> myGoingEvents(Ref ref) async {
  final String? userId = ref.watch(signedInUserIdProvider);
  if (userId == null) return const [];
  return _unwrap(await ref.watch(eventsRepositoryProvider).myGoing(userId));
}

/// Every event, drafts included, with all counts — the admin Events page.
@riverpod
Future<List<ChurchEvent>> adminEvents(Ref ref) async =>
    _unwrap(await ref.watch(eventsRepositoryProvider).allEvents());

/// Who answered one event — the admin detail panel.
@riverpod
Future<List<EventAttendee>> eventAttendees(Ref ref, String eventId) async =>
    _unwrap(await ref.watch(eventsRepositoryProvider).attendees(eventId));
