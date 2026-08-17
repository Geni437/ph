import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/data/datasources/church_settings_remote_datasource.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/church_settings_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockChurchSettingsRemoteDataSource extends Mock
    implements ChurchSettingsRemoteDataSource {}

void main() {
  group('ChurchSettingsRepositoryImpl (unconfigured — null datasource)', () {
    final repository = ChurchSettingsRepositoryImpl(null);

    test('getChurchSettings returns a network Failure', () async {
      final result = await repository.getChurchSettings();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateChurchSettings returns a network Failure', () async {
      final result = await repository.updateChurchSettings({
        'church_name': 'New Name',
      });
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('ChurchSettingsRepositoryImpl (configured — mocked datasource)', () {
    late MockChurchSettingsRemoteDataSource mockDataSource;
    late ChurchSettingsRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockChurchSettingsRemoteDataSource();
      repository = ChurchSettingsRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getChurchSettingsRow()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getChurchSettings();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful row into the domain entity', () async {
      when(() => mockDataSource.getChurchSettingsRow()).thenAnswer(
        (_) async => {
          'id': 'cs1',
          'church_name': 'Awaken City Church',
          'address': '123 Main St',
          'phone': null,
          'email': 'hello@awakencitychurch.org',
          'website_url': null,
          'facebook_url': null,
          'instagram_url': null,
          'youtube_url': null,
          'about_text': null,
          'logo_url': null,
        },
      );

      final result = await repository.getChurchSettings();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.churchName, 'Awaken City Church');
      expect(result.dataOrNull?.address, '123 Main St');
    });

    test('updateChurchSettings forwards data to the datasource', () async {
      when(
        () => mockDataSource.updateChurchSettingsRow(any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateChurchSettings({
        'church_name': 'Edited',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateChurchSettingsRow({'church_name': 'Edited'}),
      ).called(1);
    });
  });
}
