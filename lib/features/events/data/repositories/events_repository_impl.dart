import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/church_event.dart';
import '../../domain/entities/event_attendee.dart';
import '../../domain/repositories/events_repository.dart';
import '../datasources/events_remote_datasource.dart';

part 'events_repository_impl.g.dart';

const Failure _notConfigured = Failure.network(message: 'Backend is not configured.');

/// How far back to look for events that started earlier but may still be
/// running (multi-day events).
const Duration _lookBack = Duration(days: 14);

class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl(this._dataSource);

  final EventsRemoteDataSource? _dataSource;

  Future<Result<T>> _run<T>(Future<T> Function(EventsRemoteDataSource ds) body) async {
    final EventsRemoteDataSource? ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfigured);
    try {
      return Result.success(await body(ds));
    } on Failure catch (f) {
      return Result.failure(f);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Future<List<ChurchEvent>> _upcoming(EventsRemoteDataSource ds, DateTime now) async {
    final rows = await ds.publishedRows(since: now.subtract(_lookBack));
    final List<ChurchEvent> events = [
      for (final r in rows) eventFromRow(r),
    ].where((e) => !e.hasEnded(now)).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final Map<String, GoingCount> counts = await ds.goingCounts([for (final e in events) e.id]);
    return [
      for (final e in events)
        e.copyWith(goingCount: counts[e.id]?.going ?? 0, guestCount: counts[e.id]?.guests ?? 0),
    ];
  }

  @override
  Future<Result<List<ChurchEvent>>> upcoming({DateTime? now}) => _run((ds) => _upcoming(ds, now ?? DateTime.now()));

  @override
  Future<Result<ChurchEvent?>> event(String id) => _run((ds) async {
    final Map<String, dynamic>? row = await ds.eventRow(id);
    if (row == null) return null;
    final GoingCount? count = (await ds.goingCounts([id]))[id];
    return eventFromRow(row).copyWith(goingCount: count?.going ?? 0, guestCount: count?.guests ?? 0);
  });

  @override
  Future<Result<MyRsvp?>> myRsvp(String eventId, String userId) => _run((ds) async {
    final Map<String, dynamic>? row = await ds.myRsvpRow(eventId, userId);
    if (row == null) return null;
    return MyRsvp(
      eventId: eventId,
      status: RsvpStatus.fromDb(row['status'] as String?),
      guestCount: (row['guest_count'] as num?)?.toInt() ?? 0,
    );
  });

  @override
  Future<Result<List<ChurchEvent>>> myGoing(String userId, {DateTime? now}) => _run((ds) async {
    final Set<String> ids = (await ds.myGoingEventIds(userId)).toSet();
    if (ids.isEmpty) return const <ChurchEvent>[];
    final List<ChurchEvent> events = await _upcoming(ds, now ?? DateTime.now());
    return events.where((e) => ids.contains(e.id)).toList();
  });

  @override
  Future<Result<void>> setRsvp(String eventId, String userId, RsvpStatus status, int guests) => _run(
    (ds) => ds.upsertRsvp({
      'event_id': eventId,
      'user_id': userId,
      'status': status.dbValue,
      'guest_count': status == RsvpStatus.going ? guests.clamp(0, maxEventGuests) : 0,
    }),
  );

  @override
  Future<Result<List<ChurchEvent>>> allEvents() => _run((ds) async {
    final rows = await ds.allEventRows();
    return [
      for (final r in rows)
        () {
          final List<Map<String, dynamic>> answers = List<Map<String, dynamic>>.from(
            r['event_rsvps'] as List<dynamic>? ?? const [],
          );
          final Iterable<Map<String, dynamic>> going = answers.where((a) => a['status'] == 'going');
          return eventFromRow(r).copyWith(
            goingCount: going.length,
            guestCount: going.fold(0, (sum, a) => sum + ((a['guest_count'] as num?)?.toInt() ?? 0)),
            notGoingCount: answers.length - going.length,
            // A came tick only counts while the answer is still Going.
            cameCount: going.where((a) => a['attended'] == true).length,
          );
        }(),
    ];
  });

  @override
  Future<Result<void>> saveEvent(EventDraft draft) {
    String? clean(String? value) {
      final String? t = value?.trim();
      return t == null || t.isEmpty ? null : t;
    }

    final String? title = clean(draft.title);
    final String? mapUrl = clean(draft.mapUrl);
    Failure? problem;
    if (title == null) {
      problem = const Failure.validation(message: 'Give the event a title.');
    } else if (draft.endsAt != null && !draft.endsAt!.isAfter(draft.startsAt)) {
      problem = const Failure.validation(message: 'The end must be after the start.');
    } else if (mapUrl != null && !isWebLink(mapUrl)) {
      problem = const Failure.validation(message: 'The map link must start with http:// or https://');
    }
    if (problem != null) return Future.value(Result.failure(problem));

    final Map<String, dynamic> row = {
      'title': title,
      'starts_at': draft.startsAt.toUtc().toIso8601String(),
      'ends_at': draft.endsAt?.toUtc().toIso8601String(),
      'description': clean(draft.description),
      'location': clean(draft.location),
      'address': clean(draft.address),
      'map_url': mapUrl,
      'image_url': clean(draft.imageUrl),
      'is_published': draft.isPublished,
    };
    final String? id = draft.id;
    return _run((ds) => id == null ? ds.insertEvent(row) : ds.updateEvent(id, row));
  }

  @override
  Future<Result<void>> deleteEvent(String id) => _run((ds) => ds.deleteEvent(id));

  @override
  Future<Result<void>> setPublished(String id, {required bool published}) =>
      _run((ds) => ds.updateEvent(id, {'is_published': published}));

  @override
  Future<Result<List<EventAttendee>>> attendees(String eventId) => _run((ds) async {
    final rows = await ds.attendeeRows(eventId);
    return [
      for (final r in rows)
        EventAttendee(
          rsvpId: r['rsvp_id'] as String,
          userId: r['user_id'] as String,
          name: (r['display_name'] as String?)?.trim().isNotEmpty == true ? r['display_name'] as String : 'A member',
          email: r['email'] as String?,
          phone: r['phone'] as String?,
          status: RsvpStatus.fromDb(r['status'] as String?),
          guestCount: (r['guest_count'] as num?)?.toInt() ?? 0,
          attended: r['attended'] as bool? ?? false,
          answeredAt: DateTime.parse(r['answered_at'] as String).toLocal(),
        ),
    ];
  });

  @override
  Future<Result<void>> setAttended(String rsvpId, {required bool attended}) =>
      _run((ds) => ds.updateRsvp(rsvpId, {'attended': attended}));
}

ChurchEvent eventFromRow(Map<String, dynamic> r) {
  DateTime? time(String key) => r[key] == null ? null : DateTime.parse(r[key] as String).toLocal();
  return ChurchEvent(
    id: r['id'] as String,
    title: r['title'] as String,
    startsAt: time('starts_at')!,
    endsAt: time('ends_at'),
    description: r['description'] as String?,
    location: r['location'] as String?,
    address: r['address'] as String?,
    mapUrl: r['map_url'] as String?,
    imageUrl: r['image_url'] as String?,
    isPublished: r['is_published'] as bool? ?? false,
  );
}

@riverpod
EventsRepository eventsRepository(Ref ref) {
  final SupabaseClient? client = ref.watch(supabaseClientProvider);
  return EventsRepositoryImpl(client == null ? null : EventsRemoteDataSource(client));
}
