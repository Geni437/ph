import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/admin_staff.dart';
import '../../domain/entities/call_request.dart';
import '../../domain/entities/group_call.dart';
import '../../domain/entities/group_call_participant.dart';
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

  @override
  Future<Result<List<GroupCall>>> getGroupCalls() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getGroupCallRows();
      return Result.success(rows.map(_groupCallFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<GroupCall>> getGroupCall(String groupCallId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getGroupCallRow(groupCallId);
      return Result.success(_groupCallFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<GroupCallParticipant?>> getMyParticipation({
    required String groupCallId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getMyParticipationRow(
        groupCallId: groupCallId,
        userId: userId,
      );
      return Result.success(
        row == null
            ? null
            : GroupCallParticipant(
                userId: row['user_id'] as String,
                displayName: 'You',
                status: GroupCallParticipantStatus.fromRaw(row['status'] as String),
              ),
      );
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> joinOrRequestGroupCall({
    required String groupCallId,
    required String userId,
    required bool isOpenSession,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.upsertParticipationRequest(
        groupCallId: groupCallId,
        userId: userId,
        status: isOpenSession ? 'approved' : 'pending',
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> leaveGroupCall({
    required String groupCallId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteParticipation(groupCallId: groupCallId, userId: userId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<GroupCallParticipant>>> getGroupCallParticipants(
    String groupCallId,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getGroupCallParticipantRows(groupCallId);
      return Result.success(rows.map(_groupCallParticipantFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> decideGroupCallParticipant({
    required String groupCallId,
    required String userId,
    required String decidedBy,
    required bool approve,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateParticipantStatus(
        groupCallId: groupCallId,
        userId: userId,
        status: approve ? 'approved' : 'declined',
        decidedBy: decidedBy,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createGroupCall(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertGroupCall(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateGroupCall(
    String groupCallId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateGroupCallRow(groupCallId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> cancelGroupCall(String groupCallId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateGroupCallRow(groupCallId, {'status': 'cancelled'});
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> markGroupCallStarted(String groupCallId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateGroupCallRow(groupCallId, {
        'call_started_at': DateTime.now().toUtc().toIso8601String(),
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> endGroupCall(String groupCallId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateGroupCallRow(groupCallId, {
        'call_ended_at': DateTime.now().toUtc().toIso8601String(),
      });
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<int>> getPendingGroupCallParticipantCount() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final count = await ds.getPendingGroupCallParticipantCount();
      return Result.success(count);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  GroupCall _groupCallFromRow(Map<String, dynamic> row) {
    return GroupCall(
      id: row['id'] as String,
      title: row['title'] as String,
      createdBy: row['created_by'] as String,
      scheduledTime: DateTime.parse(row['scheduled_time'] as String),
      isOpen: row['is_open'] as bool,
      status: GroupCallStatus.fromRaw(row['status'] as String),
      description: row['description'] as String?,
      maxParticipants: row['max_participants'] as int?,
      callStartedAt: (row['call_started_at'] as String?) == null
          ? null
          : DateTime.parse(row['call_started_at'] as String),
      callEndedAt: (row['call_ended_at'] as String?) == null
          ? null
          : DateTime.parse(row['call_ended_at'] as String),
    );
  }

  GroupCallParticipant _groupCallParticipantFromRow(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    return GroupCallParticipant(
      userId: row['user_id'] as String,
      displayName: profile?['display_name'] as String? ?? 'Member',
      status: GroupCallParticipantStatus.fromRaw(row['status'] as String),
      avatarUrl: profile?['avatar_url'] as String?,
    );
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
