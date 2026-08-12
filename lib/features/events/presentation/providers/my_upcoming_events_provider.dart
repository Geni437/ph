import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/event.dart';

part 'my_upcoming_events_provider.g.dart';

@riverpod
Future<List<Event>> myUpcomingEvents(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(eventsRepositoryProvider);
  final result = await repository.getMyUpcomingEvents(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
