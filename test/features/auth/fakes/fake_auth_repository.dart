import 'dart:async';

import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/auth/domain/entities/app_user.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:kingdom_platform/features/auth/domain/repositories/auth_repository.dart';

const AppUser testUser = AppUser(
  id: 'user-1',
  email: 'member@kingdomplatform.app',
  emailConfirmed: true,
  displayName: 'Test Member',
);

/// Hand-written test double — lets each test decide success/failure per
/// call without a mocking framework, and exposes a controllable
/// [authStateChanges] stream for router-redirect tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failureToReturn});

  /// When non-null, every method returns this failure instead of success.
  Failure? failureToReturn;

  final StreamController<AuthStatus> _authStatusController =
      StreamController<AuthStatus>.broadcast();

  AppUser? _currentUser;

  void emitAuthStatus(AuthStatus status) {
    _currentUser = switch (status) {
      AuthStatusAuthenticated(:final user) => user,
      _ => null,
    };
    _authStatusController.add(status);
  }

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    final Failure? failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(testUser);
  }

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final Failure? failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(testUser);
  }

  @override
  Future<Result<void>> signOut() async {
    final Failure? failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> sendPasswordResetEmail({required String email}) async {
    final Failure? failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> completePasswordReset({
    required String newPassword,
  }) async {
    final Failure? failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> completePasswordResetFromLink({
    required String link,
  }) async {
    final Failure? failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Stream<AuthStatus> get authStateChanges => _authStatusController.stream;

  @override
  AppUser? get currentUser => _currentUser;

  void dispose() => _authStatusController.close();
}
