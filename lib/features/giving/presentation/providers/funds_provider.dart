import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/giving_repository_impl.dart';
import '../../domain/entities/fund.dart';

part 'funds_provider.g.dart';

@riverpod
Future<List<Fund>> funds(Ref ref) async {
  final repository = ref.watch(givingRepositoryProvider);
  final result = await repository.getFunds();
  return result.fold((failure) => throw failure, (data) => data);
}
