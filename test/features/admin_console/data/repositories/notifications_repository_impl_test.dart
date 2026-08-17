import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/data/datasources/notifications_remote_datasource.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/notifications_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockNotificationsRemoteDataSource extends Mock
    implements NotificationsRemoteDataSource {}

void main() {
  group('NotificationsRepositoryImpl (unconfigured — null datasource)', () {
    final repository = NotificationsRepositoryImpl(null);

    test('getAllNotifications returns a network Failure', () async {
      final result = await repository.getAllNotifications();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createNotification returns a network Failure', () async {
      final result = await repository.createNotification({'title': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateNotification returns a network Failure', () async {
      final result = await repository.updateNotification('n1', {
        'title': 'New',
      });
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteNotification returns a network Failure', () async {
      final result = await repository.deleteNotification('n1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('NotificationsRepositoryImpl (configured — mocked datasource)', () {
    late MockNotificationsRemoteDataSource mockDataSource;
    late NotificationsRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockNotificationsRemoteDataSource();
      repository = NotificationsRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getNotificationRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getAllNotifications();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test(
      'maps a successful row (with a null target_role) into the domain '
      'entity',
      () async {
        when(() => mockDataSource.getNotificationRows()).thenAnswer(
          (_) async => [
            {
              'id': 'n1',
              'title': 'Sunday Service Reminder',
              'body': 'Join us at 9am and 11am.',
              'target_role': null,
              'scheduled_for': '2026-01-05T00:00:00.000Z',
              'created_at': '2026-01-03T00:00:00.000Z',
            },
          ],
        );

        final result = await repository.getAllNotifications();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.title, 'Sunday Service Reminder');
        expect(result.dataOrNull?.single.targetRole, isNull);
      },
    );

    test('maps a row targeted at a specific role', () async {
      when(() => mockDataSource.getNotificationRows()).thenAnswer(
        (_) async => [
          {
            'id': 'n2',
            'title': 'New Sermon Series',
            'body': 'A new series starts next week.',
            'target_role': 'member',
            'scheduled_for': '2099-01-05T00:00:00.000Z',
            'created_at': '2026-01-03T00:00:00.000Z',
          },
        ],
      );

      final result = await repository.getAllNotifications();

      expect(result.dataOrNull?.single.targetRole.toString(), contains('member'));
    });

    test('createNotification forwards data to the datasource', () async {
      when(
        () => mockDataSource.insertNotification(any()),
      ).thenAnswer((_) async {});

      final result = await repository.createNotification({'title': 'New'});

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.insertNotification({'title': 'New'}),
      ).called(1);
    });

    test('updateNotification forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateNotificationRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateNotification('n1', {
        'title': 'Edited',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateNotificationRow('n1', {'title': 'Edited'}),
      ).called(1);
    });

    test('deleteNotification forwards the id to the datasource', () async {
      when(
        () => mockDataSource.deleteNotificationRow(any()),
      ).thenAnswer((_) async {});

      final result = await repository.deleteNotification('n1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteNotificationRow('n1')).called(1);
    });
  });
}
