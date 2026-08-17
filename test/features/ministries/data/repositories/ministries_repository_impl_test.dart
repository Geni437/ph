import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/ministries/data/datasources/ministries_remote_datasource.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockMinistriesRemoteDataSource extends Mock
    implements MinistriesRemoteDataSource {}

void main() {
  group('MinistriesRepositoryImpl (unconfigured — null datasource)', () {
    final repository = MinistriesRepositoryImpl(null);

    test('getMinistries returns a network Failure', () async {
      final result = await repository.getMinistries();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMinistry returns a network Failure', () async {
      final result = await repository.getMinistry('m1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMinistryCategories returns a network Failure', () async {
      final result = await repository.getMinistryCategories();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyMembership returns a network Failure', () async {
      final result = await repository.getMyMembership(
        userId: 'u1',
        ministryId: 'm1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyMinistries returns a network Failure', () async {
      final result = await repository.getMyMinistries('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('requestToJoin returns a network Failure', () async {
      final result = await repository.requestToJoin(
        userId: 'u1',
        ministryId: 'm1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('leaveMinistry returns a network Failure', () async {
      final result = await repository.leaveMinistry(
        userId: 'u1',
        ministryId: 'm1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMinistryMembers returns a network Failure', () async {
      final result = await repository.getMinistryMembers('m1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('decideMembership returns a network Failure', () async {
      final result = await repository.decideMembership(
        ministryId: 'm1',
        userId: 'u1',
        decidedBy: 'leader-1',
        approve: true,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('removeMember returns a network Failure', () async {
      final result = await repository.removeMember(
        ministryId: 'm1',
        userId: 'u1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createMinistry returns a network Failure', () async {
      final result = await repository.createMinistry({'name': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateMinistry returns a network Failure', () async {
      final result = await repository.updateMinistry('m1', {'name': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteMinistry returns a network Failure', () async {
      final result = await repository.deleteMinistry('m1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getPendingMembershipCount returns a network Failure', () async {
      final result = await repository.getPendingMembershipCount();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('MinistriesRepositoryImpl (configured — mocked datasource)', () {
    late MockMinistriesRemoteDataSource mockDataSource;
    late MinistriesRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockMinistriesRemoteDataSource();
      repository = MinistriesRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getMinistryRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getMinistries();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test(
      'maps a successful ministry row (with category + leader joins) '
      'into the domain entity',
      () async {
        when(() => mockDataSource.getMinistryRow('m1')).thenAnswer(
          (_) async => {
            'id': 'm1',
            'name': 'Worship Team',
            'description': null,
            'meeting_schedule': 'Sundays at 9am',
            'location': 'Main Sanctuary',
            'image_url': null,
            'category_id': 'c1',
            'ministry_categories': {'name': 'Worship'},
            'leader_id': 'leader-1',
            'profiles': {'display_name': 'Pastor John'},
          },
        );

        final result = await repository.getMinistry('m1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.name, 'Worship Team');
        expect(result.dataOrNull?.categoryName, 'Worship');
        expect(result.dataOrNull?.leaderName, 'Pastor John');
      },
    );

    test(
      'getMyMembership maps a null row to a null MinistryMembership '
      '(never requested)',
      () async {
        when(
          () => mockDataSource.getMyMembershipRow(
            userId: 'u1',
            ministryId: 'm1',
          ),
        ).thenAnswer((_) async => null);

        final result = await repository.getMyMembership(
          userId: 'u1',
          ministryId: 'm1',
        );

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, isNull);
      },
    );

    test(
      'getMyMinistries filters out rows whose joined ministry is null',
      () async {
        when(() => mockDataSource.getMyApprovedMinistryRows('u1')).thenAnswer(
          (_) async => [
            {'ministries': null},
            {
              'ministries': {
                'id': 'm1',
                'name': 'Worship Team',
                'description': null,
                'meeting_schedule': null,
                'location': null,
                'image_url': null,
                'category_id': null,
                'ministry_categories': null,
                'leader_id': null,
                'profiles': null,
              },
            },
          ],
        );

        final result = await repository.getMyMinistries('u1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, hasLength(1));
        expect(result.dataOrNull?.first.id, 'm1');
      },
    );

    test(
      'getMinistryMembers maps the joined profile into displayName/avatarUrl',
      () async {
        when(() => mockDataSource.getMinistryMemberRows('m1')).thenAnswer(
          (_) async => [
            {
              'user_id': 'u2',
              'status': 'pending',
              'profiles': {
                'display_name': 'New Requester',
                'avatar_url': null,
              },
            },
            {'user_id': 'u3', 'status': 'approved', 'profiles': null},
          ],
        );

        final result = await repository.getMinistryMembers('m1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, hasLength(2));
        expect(result.dataOrNull?.first.displayName, 'New Requester');
        // No joined profile falls back to a placeholder name rather
        // than throwing.
        expect(result.dataOrNull?.last.displayName, 'Member');
      },
    );

    test('createMinistry forwards data to the datasource', () async {
      when(() => mockDataSource.insertMinistry(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.createMinistry({'name': 'New'});

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.insertMinistry({'name': 'New'})).called(1);
    });

    test('updateMinistry forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateMinistryRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateMinistry('m1', {
        'name': 'Edited',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateMinistryRow('m1', {'name': 'Edited'}),
      ).called(1);
    });

    test('deleteMinistry forwards the id to the datasource', () async {
      when(() => mockDataSource.deleteMinistryRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deleteMinistry('m1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteMinistryRow('m1')).called(1);
    });

    test('getPendingMembershipCount returns the datasource count', () async {
      when(
        () => mockDataSource.getPendingMembershipCount(),
      ).thenAnswer((_) async => 3);

      final result = await repository.getPendingMembershipCount();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, 3);
    });
  });
}
