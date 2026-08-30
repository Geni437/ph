import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/auth_status.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_user_mapper.dart';

part 'auth_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Authentication service is not configured.',
);

/// Wraps [AuthRemoteDataSource], converting exceptions to a [Failure] via
/// [ExceptionMapper]. When [_dataSource] is null (no Supabase project
/// configured yet), every method returns [_notConfiguredFailure] instead of
/// throwing — the app must never crash without real keys, matching
/// `supabase_client_provider.dart`'s existing contract.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource? _dataSource;

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    final AuthRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    try {
      final response = await ds.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return const Result.failure(
          Failure.unexpected(message: 'Sign-in returned no user.'),
        );
      }
      return Result.success(AuthUserMapper.fromSupabaseUser(user));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final AuthRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    try {
      final response = await ds.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName},
      );
      final user = response.user;
      if (user == null) {
        return const Result.failure(
          Failure.unexpected(message: 'Sign-up returned no user.'),
        );
      }
      return Result.success(AuthUserMapper.fromSupabaseUser(user));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    final AuthRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    try {
      await ds.signOut();
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> sendPasswordResetEmail({required String email}) async {
    final AuthRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    try {
      await ds.resetPasswordForEmail(
        email,
        redirectTo: AppConfig.passwordResetRedirectUrl,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> completePasswordReset({
    required String newPassword,
  }) async {
    final AuthRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    try {
      await ds.updateUserPassword(newPassword);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> completePasswordResetFromLink({
    required String link,
  }) async {
    final AuthRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return const Result.failure(_notConfiguredFailure);
    }
    final Uri? uri = Uri.tryParse(link.trim());
    if (uri == null || (!uri.hasQuery && !uri.hasFragment)) {
      return const Result.failure(
        Failure.validation(message: "That doesn't look like a reset link."),
      );
    }
    try {
      await ds.getSessionFromUrl(uri);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Stream<AuthStatus> get authStateChanges {
    final AuthRemoteDataSource? ds = _dataSource;
    if (ds == null) {
      return Stream.value(const AuthStatus.unauthenticated());
    }
    return ds.onAuthStateChange.map((state) {
      final user = state.session?.user;
      return user == null
          ? const AuthStatus.unauthenticated()
          : AuthStatus.authenticated(AuthUserMapper.fromSupabaseUser(user));
    });
  }

  @override
  AppUser? get currentUser {
    final user = _dataSource?.currentUser;
    return user == null ? null : AuthUserMapper.fromSupabaseUser(user);
  }
}

@riverpod
AuthRepository authRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthRepositoryImpl(
    client == null ? null : AuthRemoteDataSource(client),
  );
}
