import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/data/datasources/admin_overview_remote_datasource.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_overview_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAdminOverviewRemoteDataSource extends Mock
    implements AdminOverviewRemoteDataSource {}

void main() {
  group('AdminOverviewRepositoryImpl (unconfigured — null datasource)', () {
    final repository = AdminOverviewRepositoryImpl(null);

    test('getTotalUserCount returns a network Failure', () async {
      final result = await repository.getTotalUserCount();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getNewUserCount returns a network Failure', () async {
      final result = await repository.getNewUserCount(DateTime(2026));
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('AdminOverviewRepositoryImpl (configured — mocked datasource)', () {
    late MockAdminOverviewRemoteDataSource mockDataSource;
    late AdminOverviewRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockAdminOverviewRemoteDataSource();
      repository = AdminOverviewRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getTotalUserCount()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getTotalUserCount();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('getTotalUserCount returns the datasource count', () async {
      when(
        () => mockDataSource.getTotalUserCount(),
      ).thenAnswer((_) async => 42);

      final result = await repository.getTotalUserCount();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, 42);
    });

    test('getNewUserCount forwards the cutoff to the datasource', () async {
      final since = DateTime(2026, 8, 6);
      when(
        () => mockDataSource.getNewUserCount(since),
      ).thenAnswer((_) async => 5);

      final result = await repository.getNewUserCount(since);

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, 5);
      verify(() => mockDataSource.getNewUserCount(since)).called(1);
    });
  });
}
