import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/domain/entities/admin_user.dart';
import 'package:kingdom_platform/features/admin_console/domain/repositories/admin_users_repository.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';

final AdminUser testAdminUser = AdminUser(
  id: 'u1',
  createdAt: DateTime(2026, 1, 5),
  role: UserRole.member,
  email: 'jane@example.com',
  lastSignInAt: DateTime(2026, 8, 6),
  displayName: 'Jane Doe',
);

final AdminUser testAdminUser2 = AdminUser(
  id: 'u2',
  createdAt: DateTime(2026, 2, 3),
  role: UserRole.admin,
  email: 'admin@example.com',
  displayName: 'Site Admin',
);

/// Hand-written test double — same pattern as `FakeMinistriesRepository`.
class FakeAdminUsersRepository implements AdminUsersRepository {
  FakeAdminUsersRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<AdminUser> usersToReturn = [testAdminUser, testAdminUser2];
  ({String userId, UserRole role})? lastUpdateArgs;

  @override
  Future<Result<List<AdminUser>>> getUsers() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(usersToReturn);
  }

  @override
  Future<Result<void>> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    lastUpdateArgs = (userId: userId, role: role);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  final List<AdminUserAction> managed = [];

  @override
  Future<Result<void>> manageUser(AdminUserAction action) async {
    managed.add(action);
    return const Result.success(null);
  }
}
