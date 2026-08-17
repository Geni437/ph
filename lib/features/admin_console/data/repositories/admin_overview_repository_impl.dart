import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/repositories/admin_overview_repository.dart';
import '../datasources/admin_overview_remote_datasource.dart';

part 'admin_overview_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class AdminOverviewRepositoryImpl implements AdminOverviewRepository {
  AdminOverviewRepositoryImpl(this._dataSource);

  final AdminOverviewRemoteDataSource? _dataSource;

  @override
  Future<Result<int>> getTotalUserCount() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final count = await ds.getTotalUserCount();
      return Result.success(count);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<int>> getNewUserCount(DateTime since) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final count = await ds.getNewUserCount(since);
      return Result.success(count);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }
}

@riverpod
AdminOverviewRepository adminOverviewRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return AdminOverviewRepositoryImpl(
    client == null ? null : AdminOverviewRemoteDataSource(client),
  );
}
