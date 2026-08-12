import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/growth_tracker_repository_impl.dart';
import '../../domain/entities/growth_habit.dart';

part 'growth_habits_provider.g.dart';

@riverpod
Future<List<GrowthHabit>> growthHabits(Ref ref) async {
  final repository = ref.watch(growthTrackerRepositoryProvider);
  final result = await repository.getHabits();
  return result.fold((failure) => throw failure, (data) => data);
}
