import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/data/datasources/admin_catalog_remote_datasource.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_catalog_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAdminCatalogRemoteDataSource extends Mock
    implements AdminCatalogRemoteDataSource {}

void main() {
  group('AdminCatalogRepositoryImpl (unconfigured — null datasource)', () {
    final repository = AdminCatalogRepositoryImpl(null);

    test('getRows returns a network Failure', () async {
      final result = await repository.getRows(
        table: 'dream_tags',
        orderColumn: 'sort_order',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createRow returns a network Failure', () async {
      final result = await repository.createRow(
        table: 'dream_tags',
        data: {'name': 'test'},
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateRow returns a network Failure', () async {
      final result = await repository.updateRow(
        table: 'dream_tags',
        id: 't1',
        data: {'name': 'test'},
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteRow returns a network Failure', () async {
      final result = await repository.deleteRow(table: 'dream_tags', id: 't1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('AdminCatalogRepositoryImpl (configured — mocked datasource)', () {
    late MockAdminCatalogRemoteDataSource mockDataSource;
    late AdminCatalogRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockAdminCatalogRemoteDataSource();
      repository = AdminCatalogRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(
        () => mockDataSource.getRows(table: 'dream_tags', orderColumn: 'sort_order'),
      ).thenThrow(const PostgrestException(message: 'relation does not exist'));

      final result = await repository.getRows(
        table: 'dream_tags',
        orderColumn: 'sort_order',
      );

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('passes rows straight through on success, table-agnostically', () async {
      when(
        () => mockDataSource.getRows(table: 'growth_habits', orderColumn: 'sort_order'),
      ).thenAnswer(
        (_) async => [
          {'id': 'h1', 'name': 'Prayer', 'sort_order': 0},
        ],
      );

      final result = await repository.getRows(
        table: 'growth_habits',
        orderColumn: 'sort_order',
      );

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single['name'], 'Prayer');
    });

    test('createRow forwards table and data to the datasource', () async {
      when(
        () => mockDataSource.insertRow(table: 'funds', data: {'name': 'Missions'}),
      ).thenAnswer((_) async {});

      final result = await repository.createRow(
        table: 'funds',
        data: {'name': 'Missions'},
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.insertRow(table: 'funds', data: {'name': 'Missions'}),
      ).called(1);
    });

    test('deleteRow forwards table and id to the datasource', () async {
      when(
        () => mockDataSource.deleteRow(table: 'funds', id: 'f1'),
      ).thenAnswer((_) async {});

      final result = await repository.deleteRow(table: 'funds', id: 'f1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteRow(table: 'funds', id: 'f1')).called(1);
    });
  });
}
