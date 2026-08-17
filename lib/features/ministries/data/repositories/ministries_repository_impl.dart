import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/ministry.dart';
import '../../domain/entities/ministry_category.dart';
import '../../domain/entities/ministry_member.dart';
import '../../domain/entities/ministry_membership.dart';
import '../../domain/repositories/ministries_repository.dart';
import '../datasources/ministries_remote_datasource.dart';

part 'ministries_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class MinistriesRepositoryImpl implements MinistriesRepository {
  MinistriesRepositoryImpl(this._dataSource);

  final MinistriesRemoteDataSource? _dataSource;

  @override
  Future<Result<List<Ministry>>> getMinistries() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMinistryRows();
      return Result.success(rows.map(_ministryFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<Ministry>> getMinistry(String ministryId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getMinistryRow(ministryId);
      return Result.success(_ministryFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<MinistryCategory>>> getMinistryCategories() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMinistryCategoryRows();
      return Result.success(rows.map(_ministryCategoryFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<MinistryMembership?>> getMyMembership({
    required String userId,
    required String ministryId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getMyMembershipRow(
        userId: userId,
        ministryId: ministryId,
      );
      return Result.success(row == null ? null : _membershipFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Ministry>>> getMyMinistries(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyApprovedMinistryRows(userId);
      final ministries = rows
          .where((row) => row['ministries'] != null)
          .map(
            (row) => _ministryFromRow(row['ministries'] as Map<String, dynamic>),
          )
          .toList();
      return Result.success(ministries);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> requestToJoin({
    required String userId,
    required String ministryId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.upsertMembershipRequest(userId: userId, ministryId: ministryId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> leaveMinistry({
    required String userId,
    required String ministryId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteMembership(userId: userId, ministryId: ministryId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<MinistryMember>>> getMinistryMembers(
    String ministryId,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMinistryMemberRows(ministryId);
      return Result.success(rows.map(_ministryMemberFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> decideMembership({
    required String ministryId,
    required String userId,
    required String decidedBy,
    required bool approve,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateMembershipStatus(
        ministryId: ministryId,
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
  Future<Result<void>> removeMember({
    required String ministryId,
    required String userId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteMember(ministryId: ministryId, userId: userId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createMinistry(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertMinistry(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateMinistry(
    String ministryId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateMinistryRow(ministryId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteMinistry(String ministryId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteMinistryRow(ministryId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<int>> getPendingMembershipCount() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final count = await ds.getPendingMembershipCount();
      return Result.success(count);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Ministry _ministryFromRow(Map<String, dynamic> row) {
    final category = row['ministry_categories'] as Map<String, dynamic>?;
    final leader = row['profiles'] as Map<String, dynamic>?;
    return Ministry(
      id: row['id'] as String,
      name: row['name'] as String,
      description: row['description'] as String?,
      meetingSchedule: row['meeting_schedule'] as String?,
      location: row['location'] as String?,
      imageUrl: row['image_url'] as String?,
      categoryId: row['category_id'] as String?,
      categoryName: category?['name'] as String?,
      leaderId: row['leader_id'] as String?,
      leaderName: leader?['display_name'] as String?,
    );
  }

  MinistryCategory _ministryCategoryFromRow(Map<String, dynamic> row) {
    return MinistryCategory(
      id: row['id'] as String,
      name: row['name'] as String,
    );
  }

  MinistryMembership _membershipFromRow(Map<String, dynamic> row) {
    return MinistryMembership(
      ministryId: row['ministry_id'] as String,
      status: MembershipStatus.fromRaw(row['status'] as String),
    );
  }

  MinistryMember _ministryMemberFromRow(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    return MinistryMember(
      userId: row['user_id'] as String,
      displayName: profile?['display_name'] as String? ?? 'Member',
      status: MembershipStatus.fromRaw(row['status'] as String),
      avatarUrl: profile?['avatar_url'] as String?,
    );
  }
}

@riverpod
MinistriesRepository ministriesRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return MinistriesRepositoryImpl(
    client == null ? null : MinistriesRemoteDataSource(client),
  );
}
