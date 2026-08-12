import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/event.dart';

part 'events_provider.g.dart';

@riverpod
Future<List<Event>> events(Ref ref) async {
  final repository = ref.watch(eventsRepositoryProvider);
  final result = await repository.getEvents();
  return result.fold((failure) => throw failure, (data) => data);
}
