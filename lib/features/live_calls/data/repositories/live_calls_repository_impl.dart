import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/admin_staff.dart';
import '../../domain/entities/call_request.dart';
import '../../domain/repositories/live_calls_repository.dart';
import '../datasources/live_calls_remote_datasource.dart';

part 'live_calls_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class LiveCallsRepositoryImpl implements LiveCallsRepository {
  LiveCallsRepositoryImpl(this._dataSource);

  final LiveCallsRemoteDataSource? _dataSource;

  @override
  Future<Result<List<AdminStaff>>> getAdminStaff() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAdminStaffRows();
      return Result.success(rows.map(_adminStaffFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<CallRequest>>> getMyCallRequests(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyCallRequestRows(userId);
      return Result.success(rows.map(_callRequestFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<CallRequest>> getCallRequest(String requestId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getCallRequestRow(requestId);
      return Result.success(_callRequestFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> requestCall({
    required String requesterId,
    required DateTime preferredTime,
    required String reason,
    String? assignedAdminId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertCallRequest({
        'requester_id': requesterId,
        'preferred_time': preferredTime.toUtc().toIso8601String(),
        'reason': reason,
        if (assignedAdminId != null) 'assigned_admin_id': assignedAdminId,
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> cancelCallRequest({
    required String requestId,
    required String requesterId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.cancelCallRequestRow(
        requestId: requestId,
        requesterId: requesterId,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<CallRequest>>> getAdminCallRequests() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAdminCallRequestRows();
      return Result.success(rows.map(_callRequestFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> decideCallRequest({
    required String requestId,
    required String decidedBy,
    required bool approve,
    String? assignedAdminId,
    DateTime? scheduledTime,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateCallRequestRow(requestId, {
        'status': approve ? 'approved' : 'declined',
        'decided_by': decidedBy,
        'decided_at': DateTime.now().toUtc().toIso8601String(),
        // An approved request can never be left unassigned.
        if (approve) 'assigned_admin_id': assignedAdminId ?? decidedBy,
        if (approve && scheduledTime != null)
          'scheduled_time': scheduledTime.toUtc().toIso8601String(),
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> rescheduleCallRequest({
    required String requestId,
    required DateTime newTime,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final current = await ds.getCallRequestRow(requestId);
      await ds.updateCallRequestRow(requestId, {
        'scheduled_time': newTime.toUtc().toIso8601String(),
        'previous_scheduled_time': current['scheduled_time'],
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> assignCallRequest({
    required String requestId,
    required String adminId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateCallRequestRow(requestId, {'assigned_admin_id': adminId});
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> markCallStarted(String requestId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateCallRequestRow(requestId, {
        'call_started_at': DateTime.now().toUtc().toIso8601String(),
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> markCallEnded(String requestId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateCallRequestRow(requestId, {
        'call_ended_at': DateTime.now().toUtc().toIso8601String(),
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  AdminStaff _adminStaffFromRow(Map<String, dynamic> row) {
    return AdminStaff(
      id: row['id'] as String,
      displayName: row['display_name'] as String? ?? 'Admin',
      avatarUrl: row['avatar_url'] as String?,
    );
  }

  CallRequest _callRequestFromRow(Map<String, dynamic> row) {
    final requester = row['requester'] as Map<String, dynamic>?;
    final assignedAdmin = row['assigned_admin'] as Map<String, dynamic>?;
    return CallRequest(
      id: row['id'] as String,
      requesterId: row['requester_id'] as String,
      requesterName: requester?['display_name'] as String? ?? 'Member',
      requesterAvatarUrl: requester?['avatar_url'] as String?,
      assignedAdminId: row['assigned_admin_id'] as String?,
      assignedAdminName: assignedAdmin?['display_name'] as String?,
      preferredTime: DateTime.parse(row['preferred_time'] as String),
      scheduledTime: (row['scheduled_time'] as String?) == null
          ? null
          : DateTime.parse(row['scheduled_time'] as String),
      previousScheduledTime: (row['previous_scheduled_time'] as String?) == null
          ? null
          : DateTime.parse(row['previous_scheduled_time'] as String),
      reason: row['reason'] as String,
      status: CallRequestStatus.fromRaw(row['status'] as String),
      callStartedAt: (row['call_started_at'] as String?) == null
          ? null
          : DateTime.parse(row['call_started_at'] as String),
      callEndedAt: (row['call_ended_at'] as String?) == null
          ? null
          : DateTime.parse(row['call_ended_at'] as String),
    );
  }
}

@riverpod
LiveCallsRepository liveCallsRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return LiveCallsRepositoryImpl(
    client == null ? null : LiveCallsRemoteDataSource(client),
  );
}
