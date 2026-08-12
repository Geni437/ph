import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/giving_repository_impl.dart';
import '../../domain/entities/recurring_gift.dart';

part 'recurring_gifts_provider.g.dart';

@riverpod
Future<List<RecurringGift>> recurringGifts(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(givingRepositoryProvider);
  final result = await repository.getRecurringGifts(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
