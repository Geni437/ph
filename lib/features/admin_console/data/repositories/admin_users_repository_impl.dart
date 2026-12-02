import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/repositories/admin_users_repository.dart';
import '../datasources/admin_users_remote_datasource.dart';

part 'admin_users_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class AdminUsersRepositoryImpl implements AdminUsersRepository {
  AdminUsersRepositoryImpl(this._dataSource);

  final AdminUsersRemoteDataSource? _dataSource;

  @override
  Future<Result<List<AdminUser>>> getUsers() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getUserRows();
      return Result.success(rows.map(_userFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateUserRole(userId: userId, role: role.name);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> manageUser(AdminUserAction action) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    final Map<String, dynamic> body = switch (action) {
      EditUserDetails(:final displayName, :final email, :final phone) => {
        'action': 'update',
        'displayName': ?displayName,
        'email': ?email,
        'phone': ?phone,
      },
      SetUserPassword(:final password) => {'action': 'set_password', 'password': password},
      SuspendUser(:final suspend) => {'action': suspend ? 'suspend' : 'reactivate'},
      DeleteUser() => {'action': 'delete'},
    };
    body['userId'] = action.userId;
    try {
      await ds.manageUser(body);
      return const Result.success(null);
    } on FunctionException catch (e) {
      final Object? details = e.details;
      final String? message = details is Map ? details['error'] as String? : null;
      return Result.failure(Failure.server(message: message ?? 'The change was not saved (${e.status}).'));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  AdminUser _userFromRow(Map<String, dynamic> row) {
    return AdminUser(
      id: row['id'] as String,
      createdAt: DateTime.parse(row['createdAt'] as String),
      role: UserRole.fromRaw(row['role'] as String),
      email: row['email'] as String?,
      lastSignInAt: row['lastSignInAt'] == null ? null : DateTime.parse(row['lastSignInAt'] as String),
      displayName: row['displayName'] as String?,
      avatarUrl: row['avatarUrl'] as String?,
      phone: row['phone'] as String?,
      suspended: (row['suspended'] as bool?) ?? false,
    );
  }
}

@riverpod
AdminUsersRepository adminUsersRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return AdminUsersRepositoryImpl(
    client == null ? null : AdminUsersRemoteDataSource(client),
  );
}
