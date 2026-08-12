import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/giving_repository_impl.dart';
import '../../domain/entities/gift.dart';

part 'gift_history_provider.g.dart';

@riverpod
Future<List<Gift>> giftHistory(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(givingRepositoryProvider);
  final result = await repository.getGiftHistory(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
