import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:kingdom_platform/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRemoteDataSource extends Mock
    implements ProfileRemoteDataSource {}

void main() {
  test(
    'getProfile returns a network Failure when unconfigured (null datasource)',
    () async {
      final repository = ProfileRepositoryImpl(null);

      final result = await repository.getProfile('user-1');

      expect(result.failureOrNull, isA<NetworkFailure>());
    },
  );

  test('maps a successful row into the domain Profile', () async {
    final mockDataSource = MockProfileRemoteDataSource();
    when(() => mockDataSource.getProfileRow('user-1')).thenAnswer(
      (_) async => {
        'id': 'user-1',
        'display_name': 'Ann',
        'role': 'admin',
        'avatar_url': null,
      },
    );
    final repository = ProfileRepositoryImpl(mockDataSource);

    final result = await repository.getProfile('user-1');

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull?.displayName, 'Ann');
    expect(result.dataOrNull?.role.name, 'admin');
  });
}
