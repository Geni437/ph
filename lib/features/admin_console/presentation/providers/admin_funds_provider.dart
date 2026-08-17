import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../giving/data/repositories/giving_repository_impl.dart';
import '../../../giving/domain/entities/fund.dart';

part 'admin_funds_provider.g.dart';

/// Every fund regardless of active state — unlike `GivingRepository`'s
/// `getFunds()`, which only returns active ones for the member giving
/// screen.
@riverpod
Future<List<Fund>> adminFunds(Ref ref) async {
  final repository = ref.watch(givingRepositoryProvider);
  final result = await repository.getAllFunds();
  return result.fold((failure) => throw failure, (data) => data);
}
