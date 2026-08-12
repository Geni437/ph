import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/event_category.dart';

part 'event_categories_provider.g.dart';

@riverpod
Future<List<EventCategory>> eventCategories(Ref ref) async {
  final repository = ref.watch(eventsRepositoryProvider);
  final result = await repository.getEventCategories();
  return result.fold((failure) => throw failure, (data) => data);
}
