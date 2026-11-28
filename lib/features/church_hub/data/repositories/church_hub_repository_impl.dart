import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/featured_sermon.dart';
import '../../domain/entities/service_time.dart';
import '../../domain/repositories/church_hub_repository.dart';
import '../datasources/church_hub_remote_datasource.dart';

part 'church_hub_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class ChurchHubRepositoryImpl implements ChurchHubRepository {
  ChurchHubRepositoryImpl(this._dataSource);

  final ChurchHubRemoteDataSource? _dataSource;

  @override
  Future<Result<List<ServiceTime>>> getServiceTimes() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getServiceTimeRows();
      return Result.success(rows.map(_serviceTimeFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<FeaturedSermon?>> getFeaturedSermon() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getFeaturedSermonRow();
      return Result.success(row == null ? null : _featuredSermonFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<ServiceTime>>> getAllServiceTimes() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllServiceTimeRows();
      return Result.success(rows.map(_serviceTimeFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createServiceTime(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertServiceTime(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateServiceTime(
    String id,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateServiceTimeRow(id, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteServiceTime(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteServiceTimeRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  ServiceTime _serviceTimeFromRow(Map<String, dynamic> row) {
    return ServiceTime(
      id: row['id'] as String,
      label: row['label'] as String,
      dayOfWeek: row['day_of_week'] as int,
      startTime: row['start_time'] as String,
      location: row['location'] as String?,
      isActive: row['is_active'] as bool? ?? true,
      sortOrder: row['sort_order'] as int? ?? 0,
    );
  }

  FeaturedSermon _featuredSermonFromRow(Map<String, dynamic> row) {
    return FeaturedSermon(
      id: row['id'] as String,
      title: row['title'] as String,
      publishedAt: DateTime.parse(row['published_at'] as String),
      speaker: row['speaker'] as String?,
      series: row['series'] as String?,
      thumbnailUrl: row['thumbnail_url'] as String?,
    );
  }
}

@riverpod
ChurchHubRepository churchHubRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return ChurchHubRepositoryImpl(
    client == null ? null : ChurchHubRemoteDataSource(client),
  );
}
