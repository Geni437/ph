import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/data/datasources/admin_users_remote_datasource.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_users_repository_impl.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAdminUsersRemoteDataSource extends Mock
    implements AdminUsersRemoteDataSource {}

void main() {
  group('AdminUsersRepositoryImpl (unconfigured — null datasource)', () {
    final repository = AdminUsersRepositoryImpl(null);

    test('getUsers returns a network Failure', () async {
      final result = await repository.getUsers();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateUserRole returns a network Failure', () async {
      final result = await repository.updateUserRole(
        userId: 'u1',
        role: UserRole.admin,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('AdminUsersRepositoryImpl (configured — mocked datasource)', () {
    late MockAdminUsersRemoteDataSource mockDataSource;
    late AdminUsersRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockAdminUsersRemoteDataSource();
      repository = AdminUsersRepositoryImpl(mockDataSource);
    });

    test('maps a thrown FunctionException to a Failure', () async {
      when(() => mockDataSource.getUserRows()).thenThrow(
        const FunctionException(status: 403, reasonPhrase: 'Forbidden'),
      );

      final result = await repository.getUsers();

      expect(result.isFailure, isTrue);
    });

    test('maps a successful row into the domain entity', () async {
      when(() => mockDataSource.getUserRows()).thenAnswer(
        (_) async => [
          {
            'id': 'u1',
            'email': 'jane@example.com',
            'createdAt': '2026-01-05T00:00:00.000Z',
            'lastSignInAt': '2026-08-01T00:00:00.000Z',
            'displayName': 'Jane Doe',
            'avatarUrl': null,
            'role': 'admin',
          },
        ],
      );

      final result = await repository.getUsers();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, hasLength(1));
      expect(result.dataOrNull?.first.displayName, 'Jane Doe');
      expect(result.dataOrNull?.first.role, UserRole.admin);
    });

    test(
      'maps a null lastSignInAt (never signed in) without throwing',
      () async {
        when(() => mockDataSource.getUserRows()).thenAnswer(
          (_) async => [
            {
              'id': 'u2',
              'email': null,
              'createdAt': '2026-01-05T00:00:00.000Z',
              'lastSignInAt': null,
              'displayName': null,
              'avatarUrl': null,
              'role': 'member',
            },
          ],
        );

        final result = await repository.getUsers();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.first.lastSignInAt, isNull);
        expect(result.dataOrNull?.first.role, UserRole.member);
      },
    );

    test('updateUserRole forwards the raw role name to the datasource', () async {
      when(
        () => mockDataSource.updateUserRole(userId: any(named: 'userId'), role: any(named: 'role')),
      ).thenAnswer((_) async {});

      final result = await repository.updateUserRole(
        userId: 'u1',
        role: UserRole.admin,
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateUserRole(userId: 'u1', role: 'admin'),
      ).called(1);
    });
  });
}
