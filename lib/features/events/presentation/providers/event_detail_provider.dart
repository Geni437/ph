import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/event.dart';

part 'event_detail_provider.g.dart';

@riverpod
Future<Event> eventDetail(Ref ref, String eventId) async {
  final repository = ref.watch(eventsRepositoryProvider);
  final result = await repository.getEvent(eventId);
  return result.fold((failure) => throw failure, (data) => data);
}
