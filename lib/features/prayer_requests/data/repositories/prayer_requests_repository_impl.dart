import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/admin_prayer_request.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_request_status.dart';
import '../../domain/repositories/prayer_requests_repository.dart';
import '../datasources/prayer_requests_remote_datasource.dart';

part 'prayer_requests_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class PrayerRequestsRepositoryImpl implements PrayerRequestsRepository {
  PrayerRequestsRepositoryImpl(this._dataSource);

  final PrayerRequestsRemoteDataSource? _dataSource;

  @override
  Future<Result<void>> submitRequest({
    required String userId,
    required String message,
    required bool isAnonymous,
    String? ministryId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertPrayerRequest(
        userId: userId,
        ministryId: ministryId,
        isAnonymous: isAnonymous,
        message: message,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<PrayerRequest>>> getMyPrayerRequests(
    String userId,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyPrayerRequestRows(userId);
      return Result.success(rows.map(_prayerRequestFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<AdminPrayerRequest>>> getPrayerRequestsForReview() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getPrayerRequestRowsForReview();
      return Result.success(rows.map(_adminPrayerRequestFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateStatus({
    required String id,
    required PrayerRequestStatus status,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateStatus(id: id, status: status.raw);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> submitReply({
    required String id,
    required String reply,
    required String repliedBy,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.submitReply(id: id, reply: reply, repliedBy: repliedBy);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  PrayerRequest _prayerRequestFromRow(Map<String, dynamic> row) {
    final ministry = row['ministries'] as Map<String, dynamic>?;
    final repliedAt = row['replied_at'] as String?;
    return PrayerRequest(
      id: row['id'] as String,
      message: row['message'] as String,
      status: PrayerRequestStatus.fromRaw(row['status'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
      ministryId: row['ministry_id'] as String?,
      ministryName: ministry?['name'] as String?,
      adminReply: row['admin_reply'] as String?,
      repliedAt: repliedAt == null ? null : DateTime.parse(repliedAt),
    );
  }

  AdminPrayerRequest _adminPrayerRequestFromRow(Map<String, dynamic> row) {
    final ministry = row['ministries'] as Map<String, dynamic>?;
    final profile = row['profiles'] as Map<String, dynamic>?;
    return AdminPrayerRequest(
      id: row['id'] as String,
      message: row['message'] as String,
      isAnonymous: row['is_anonymous'] as bool,
      status: PrayerRequestStatus.fromRaw(row['status'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
      requesterName: profile?['display_name'] as String?,
      ministryId: row['ministry_id'] as String?,
      ministryName: ministry?['name'] as String?,
      adminReply: row['admin_reply'] as String?,
    );
  }
}

@riverpod
PrayerRequestsRepository prayerRequestsRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return PrayerRequestsRepositoryImpl(
    client == null ? null : PrayerRequestsRemoteDataSource(client),
  );
}
