import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_category.dart';
import '../../domain/entities/event_rsvp.dart';
import '../../domain/repositories/events_repository.dart';
import '../datasources/events_remote_datasource.dart';

part 'events_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl(this._dataSource);

  final EventsRemoteDataSource? _dataSource;

  @override
  Future<Result<List<Event>>> getEvents() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getEventRows();
      return Result.success(rows.map(_eventFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<Event>> getEvent(String eventId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getEventRow(eventId);
      return Result.success(_eventFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<EventCategory>>> getEventCategories() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getEventCategoryRows();
      return Result.success(rows.map(_eventCategoryFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<EventRsvp?>> getMyRsvp({
    required String userId,
    required String eventId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getMyRsvpRow(userId: userId, eventId: eventId);
      return Result.success(row == null ? null : _eventRsvpFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Event>>> getMyUpcomingEvents(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyGoingRsvpRows(userId);
      final now = DateTime.now();
      final events = rows
          .where((row) => row['events'] != null)
          .map((row) => _eventFromRow(row['events'] as Map<String, dynamic>))
          .where((event) => event.startsAt.isAfter(now))
          .toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
      return Result.success(events);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> setRsvp({
    required String userId,
    required String eventId,
    required RsvpStatus status,
    required int guestCount,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.upsertRsvp(
        userId: userId,
        eventId: eventId,
        status: status.raw,
        guestCount: guestCount,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Event>>> getAllEvents() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllEventRows();
      return Result.success(rows.map(_eventFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createEvent(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertEvent(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateEvent(
    String eventId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateEventRow(eventId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteEvent(String eventId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteEventRow(eventId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Event _eventFromRow(Map<String, dynamic> row) {
    final category = row['event_categories'] as Map<String, dynamic>?;
    return Event(
      id: row['id'] as String,
      title: row['title'] as String,
      startsAt: DateTime.parse(row['starts_at'] as String),
      endsAt: row['ends_at'] == null
          ? null
          : DateTime.parse(row['ends_at'] as String),
      description: row['description'] as String?,
      location: row['location'] as String?,
      imageUrl: row['image_url'] as String?,
      categoryId: row['category_id'] as String?,
      categoryName: category?['name'] as String?,
    );
  }

  EventCategory _eventCategoryFromRow(Map<String, dynamic> row) {
    return EventCategory(id: row['id'] as String, name: row['name'] as String);
  }

  EventRsvp _eventRsvpFromRow(Map<String, dynamic> row) {
    return EventRsvp(
      eventId: row['event_id'] as String,
      status: RsvpStatus.fromRaw(row['status'] as String),
      guestCount: row['guest_count'] as int,
    );
  }
}

@riverpod
EventsRepository eventsRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return EventsRepositoryImpl(
    client == null ? null : EventsRemoteDataSource(client),
  );
}
