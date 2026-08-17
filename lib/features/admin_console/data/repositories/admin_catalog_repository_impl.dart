import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/repositories/admin_catalog_repository.dart';
import '../datasources/admin_catalog_remote_datasource.dart';

part 'admin_catalog_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class AdminCatalogRepositoryImpl implements AdminCatalogRepository {
  AdminCatalogRepositoryImpl(this._dataSource);

  final AdminCatalogRemoteDataSource? _dataSource;

  @override
  Future<Result<List<Map<String, dynamic>>>> getRows({
    required String table,
    required String orderColumn,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getRows(table: table, orderColumn: orderColumn);
      return Result.success(rows);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createRow({
    required String table,
    required Map<String, dynamic> data,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertRow(table: table, data: data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateRow({
    required String table,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateRow(table: table, id: id, data: data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteRow({
    required String table,
    required String id,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteRow(table: table, id: id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }
}

@riverpod
AdminCatalogRepository adminCatalogRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return AdminCatalogRepositoryImpl(
    client == null ? null : AdminCatalogRemoteDataSource(client),
  );
}
