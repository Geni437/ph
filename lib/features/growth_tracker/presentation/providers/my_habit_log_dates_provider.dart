import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/growth_tracker_repository_impl.dart';
import '../../domain/entities/habit_log_date.dart';

part 'my_habit_log_dates_provider.g.dart';

@riverpod
Future<List<HabitLogDate>> myHabitLogDates(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(growthTrackerRepositoryProvider);
  final result = await repository.getMyLogDates(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
