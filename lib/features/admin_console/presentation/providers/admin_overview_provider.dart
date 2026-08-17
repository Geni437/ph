import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../ministries/data/repositories/ministries_repository_impl.dart';
import '../../data/repositories/admin_overview_repository_impl.dart';

part 'admin_overview_provider.g.dart';

@riverpod
Future<int> totalUserCount(Ref ref) async {
  final repository = ref.watch(adminOverviewRepositoryProvider);
  final result = await repository.getTotalUserCount();
  return result.fold((failure) => throw failure, (data) => data);
}

/// Profiles created in the last 7 days.
@riverpod
Future<int> newUserCount(Ref ref) async {
  final repository = ref.watch(adminOverviewRepositoryProvider);
  final since = DateTime.now().subtract(const Duration(days: 7));
  final result = await repository.getNewUserCount(since);
  return result.fold((failure) => throw failure, (data) => data);
}

/// Pending membership requests across every ministry — see
/// `MinistriesRepository.getPendingMembershipCount`.
@riverpod
Future<int> pendingMembershipCount(Ref ref) async {
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getPendingMembershipCount();
  return result.fold((failure) => throw failure, (data) => data);
}
