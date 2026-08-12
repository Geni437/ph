import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/event_summary.dart';

part 'upcoming_events_provider.g.dart';

@riverpod
Future<List<EventSummary>> upcomingEvents(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getUpcomingEvents();
  return result.fold((failure) => throw failure, (data) => data);
}
