import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../events/data/repositories/events_repository_impl.dart';
import '../../../events/domain/entities/event.dart';
import '../../../events/domain/entities/event_category.dart';

part 'admin_events_provider.g.dart';

/// Every event regardless of date — `EventsRepository.getEvents()` only
/// returns *upcoming* ones for the member feed, so the admin list uses
/// the dedicated `getAllEvents()` instead.
@riverpod
Future<List<Event>> adminEvents(Ref ref) async {
  final repository = ref.watch(eventsRepositoryProvider);
  final result = await repository.getAllEvents();
  return result.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<List<EventCategory>> adminEventCategories(Ref ref) async {
  final repository = ref.watch(eventsRepositoryProvider);
  final result = await repository.getEventCategories();
  return result.fold((failure) => throw failure, (data) => data);
}
