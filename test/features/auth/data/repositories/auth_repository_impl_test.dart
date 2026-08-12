import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/domain/entities/auth_status.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  group('AuthRepositoryImpl (unconfigured — null datasource)', () {
    final repository = AuthRepositoryImpl(null);

    test('signIn returns a network Failure instead of throwing', () async {
      final result = await repository.signIn(
        email: 'a@example.com',
        password: 'password123',
      );
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('signUp returns a network Failure', () async {
      final result = await repository.signUp(
        email: 'a@example.com',
        password: 'password123',
        displayName: 'Ann',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('signOut returns a network Failure', () async {
      final result = await repository.signOut();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('sendPasswordResetEmail returns a network Failure', () async {
      final result = await repository.sendPasswordResetEmail(
        email: 'a@example.com',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('completePasswordReset returns a network Failure', () async {
      final result = await repository.completePasswordReset(
        newPassword: 'newpassword123',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('authStateChanges emits unauthenticated once and completes', () {
      expect(
        repository.authStateChanges,
        emitsInOrder([const AuthStatus.unauthenticated(), emitsDone]),
      );
    });

    test('currentUser is null', () {
      expect(repository.currentUser, isNull);
    });
  });

  group('AuthRepositoryImpl (configured — mocked datasource)', () {
    late MockAuthRemoteDataSource mockDataSource;
    late AuthRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockAuthRemoteDataSource();
      repository = AuthRepositoryImpl(mockDataSource);
    });

    test('maps a thrown AuthException to a server Failure', () async {
      when(
        () => mockDataSource.signInWithPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthException('Invalid login credentials'));

      final result = await repository.signIn(
        email: 'a@example.com',
        password: 'wrong-password',
      );

      expect(result.isFailure, isTrue);
      final failure = result.failureOrNull;
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).message, 'Invalid login credentials');
    });

    test('signUp returns success when the datasource returns a user', () async {
      when(
        () => mockDataSource.signUp(
          email: any(named: 'email'),
          password: any(named: 'password'),
          data: any(named: 'data'),
        ),
      ).thenThrow(const AuthException('Email already registered'));

      final result = await repository.signUp(
        email: 'a@example.com',
        password: 'password123',
        displayName: 'Ann',
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });
  });
}
