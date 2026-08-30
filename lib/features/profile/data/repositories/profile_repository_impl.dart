import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

part 'profile_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._dataSource);

  final ProfileRemoteDataSource? _dataSource;

  @override
  Future<Result<Profile>> getProfile(String userId) async {
    final ProfileRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    try {
      final row = await ds.getProfileRow(userId);
      return Result.success(_profileFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateAvatarUrl(String userId, String? avatarUrl) async {
    final ProfileRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    try {
      await ds.updateAvatarUrl(userId, avatarUrl);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Profile _profileFromRow(Map<String, dynamic> row) {
    return Profile(
      id: row['id'] as String,
      displayName: row['display_name'] as String,
      role: UserRole.fromRaw(row['role'] as String),
      avatarUrl: row['avatar_url'] as String?,
    );
  }
}

@riverpod
ProfileRepository profileRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return ProfileRepositoryImpl(
    client == null ? null : ProfileRemoteDataSource(client),
  );
}
