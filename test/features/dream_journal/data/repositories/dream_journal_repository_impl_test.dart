import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/dream_journal/data/datasources/dream_journal_remote_datasource.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/domain/entities/dream_mood.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockDreamJournalRemoteDataSource extends Mock
    implements DreamJournalRemoteDataSource {}

void main() {
  group('DreamJournalRepositoryImpl (unconfigured — null datasource)', () {
    final repository = DreamJournalRepositoryImpl(null);

    test('getTags returns a network Failure', () async {
      final result = await repository.getTags();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyEntries returns a network Failure', () async {
      final result = await repository.getMyEntries('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createEntry returns a network Failure', () async {
      final result = await repository.createEntry(
        userId: 'u1',
        description: 'test',
        dreamDate: DateTime(2026, 8, 10),
        isShared: false,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateEntry returns a network Failure', () async {
      final result = await repository.updateEntry(
        id: 'd1',
        description: 'test',
        dreamDate: DateTime(2026, 8, 10),
        isShared: false,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteEntry returns a network Failure', () async {
      final result = await repository.deleteEntry('d1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getSharedEntriesForReview returns a network Failure', () async {
      final result = await repository.getSharedEntriesForReview();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('submitInterpretationReply returns a network Failure', () async {
      final result = await repository.submitInterpretationReply(
        id: 'd1',
        reply: 'reply',
        repliedBy: 'admin1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('DreamJournalRepositoryImpl (configured — mocked datasource)', () {
    late MockDreamJournalRemoteDataSource mockDataSource;
    late DreamJournalRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockDreamJournalRemoteDataSource();
      repository = DreamJournalRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getMyEntryRows('u1')).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getMyEntries('u1');

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test(
      'maps a successful entry row (with tag join) into the domain entity',
      () async {
        when(() => mockDataSource.getMyEntryRows('u1')).thenAnswer(
          (_) async => [
            {
              'id': 'd1',
              'title': 'Flying dream',
              'description': 'I was flying.',
              'dream_date': '2026-08-10',
              'mood': 'peaceful',
              'interpretation_notes': null,
              'tag_id': 't1',
              'dream_tags': {'name': 'Prophetic'},
              'is_shared': false,
              'interpretation_reply': null,
              'replied_at': null,
              'created_at': '2026-08-10T00:00:00.000Z',
            },
          ],
        );

        final result = await repository.getMyEntries('u1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.tagName, 'Prophetic');
        expect(result.dataOrNull?.single.mood?.raw, 'peaceful');
      },
    );

    test(
      'maps a shared review row (with disambiguated profile join) into '
      'AdminDreamEntry',
      () async {
        when(() => mockDataSource.getSharedEntryRows()).thenAnswer(
          (_) async => [
            {
              'id': 'd2',
              'title': null,
              'description': 'A recurring dream.',
              'dream_date': '2026-08-09',
              'mood': null,
              'dream_tags': null,
              'profiles': {'display_name': 'Jane Doe'},
              'interpretation_reply': null,
              'created_at': '2026-08-09T00:00:00.000Z',
            },
          ],
        );

        final result = await repository.getSharedEntriesForReview();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.requesterName, 'Jane Doe');
      },
    );

    test('createEntry sends the mood raw value to the datasource', () async {
      when(
        () => mockDataSource.insertEntry(
          userId: 'u1',
          description: 'test',
          dreamDate: DateTime(2026, 8, 10),
          mood: 'peaceful',
          isShared: false,
        ),
      ).thenAnswer((_) async {});

      final result = await repository.createEntry(
        userId: 'u1',
        description: 'test',
        dreamDate: DateTime(2026, 8, 10),
        isShared: false,
        mood: DreamMood.peaceful,
      );

      expect(result.isSuccess, isTrue);
    });
  });
}
