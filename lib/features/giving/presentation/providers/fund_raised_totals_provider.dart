import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/giving_repository_impl.dart';

part 'fund_raised_totals_provider.g.dart';

/// Fund id -> total succeeded-gift cents, for the campaign progress
/// bars on the causes list and fund detail screens.
@riverpod
Future<Map<String, int>> fundRaisedTotals(Ref ref) async {
  final repository = ref.watch(givingRepositoryProvider);
  final result = await repository.getFundRaisedTotals();
  return result.fold((failure) => throw failure, (data) => data);
}
