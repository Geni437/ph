import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/giving_repository_impl.dart';
import '../../domain/entities/admin_recurring_gift.dart';

part 'all_recurring_gifts_provider.g.dart';

/// Admin-only in practice — RLS (`recurring_gifts_admin_select`) returns
/// every member's recurring gifts to an admin, an empty list to anyone
/// else.
@riverpod
Future<List<AdminRecurringGift>> allRecurringGifts(Ref ref) async {
  final repository = ref.watch(givingRepositoryProvider);
  final result = await repository.getAllRecurringGifts();
  return result.fold((failure) => throw failure, (data) => data);
}
