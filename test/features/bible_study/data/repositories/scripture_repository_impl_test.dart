import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/db/app_database.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/bible_study/data/datasources/scripture_remote_datasource.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/scripture_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late AppDatabase db;
  late ScriptureRepositoryImpl repository;

  setUp(() {
    mockDio = MockDio();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ScriptureRepositoryImpl(
      ScriptureRemoteDataSource(mockDio),
      db,
      isOnline: true,
    );
  });

  tearDown(() => db.close());

  test('parses verses and translation from a successful response', () async {
    when(() => mockDio.get<Map<String, dynamic>>(any())).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(),
        data: {
          'reference': 'John 3:16-17',
          'translation_name': 'World English Bible',
          'verses': [
            {'verse': 16, 'text': 'For God so loved the world...'},
            {'verse': 17, 'text': "For God didn't send his Son..."},
          ],
        },
      ),
    );

    final result = await repository.getPassage('John 3:16-17');

    expect(result.isSuccess, isTrue);
    final passage = result.dataOrNull!;
    expect(passage.reference, 'John 3:16-17');
    expect(passage.translationName, 'World English Bible');
    expect(passage.verses, hasLength(2));
    expect(passage.verses.first.number, 16);
    expect(passage.verses.first.text, 'For God so loved the world...');
  });

  test('only fetches the first citation when multiple are separated by ;', () async {
    when(() => mockDio.get<Map<String, dynamic>>(any())).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(),
        data: {
          'reference': 'Hebrews 11:1',
          'translation_name': 'World English Bible',
          'verses': [
            {'verse': 1, 'text': 'Now faith is assurance...'},
          ],
        },
      ),
    );

    await repository.getPassage('Hebrews 11:1; James 2:17');

    final captured = verify(
      () => mockDio.get<Map<String, dynamic>>(captureAny()),
    ).captured;
    expect(captured.single, contains('Hebrews%2011%3A1'));
  });

  test('maps a thrown DioException to a Failure', () async {
    when(() => mockDio.get<Map<String, dynamic>>(any())).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repository.getPassage('John 3:16');

    expect(result.isFailure, isTrue);
    expect(result.failureOrNull, isA<NetworkFailure>());
  });

  group('getChapter (local-first caching)', () {
    Response<Map<String, dynamic>> johnThreeResponse() => Response(
      requestOptions: RequestOptions(),
      data: {
        'reference': 'John 3',
        'translation_name': 'World English Bible',
        'verses': [
          {'verse': 16, 'text': 'For God so loved the world...'},
        ],
      },
    );

    test('fetches and caches on a cold (uncached) call', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(any()),
      ).thenAnswer((_) async => johnThreeResponse());

      final result = await repository.getChapter('John', 3);

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull!.verses.single.number, 16);
      final cached = await db.select(db.cachedScripturePassages).getSingle();
      expect(cached.book, 'John');
      expect(cached.chapter, 3);
    });

    test(
      'a cached chapter returns immediately even if the background '
      'refresh call never completes',
      () async {
        when(
          () => mockDio.get<Map<String, dynamic>>(any()),
        ).thenAnswer((_) async => johnThreeResponse());
        await repository.getChapter('John', 3);

        // The background revalidation fetch (fired but not awaited by
        // getChapter) is stubbed to hang forever — if getChapter's
        // returned Future depended on it, this test would time out.
        when(
          () => mockDio.get<Map<String, dynamic>>(any()),
        ).thenAnswer((_) => Completer<Response<Map<String, dynamic>>>().future);

        final result = await repository.getChapter('John', 3);

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull!.verses.single.number, 16);
      },
    );

    test('offline with nothing cached returns a Failure.cache, not a network call', () async {
      final offlineRepository = ScriptureRepositoryImpl(
        ScriptureRemoteDataSource(mockDio),
        db,
        isOnline: false,
      );

      final result = await offlineRepository.getChapter('Genesis', 1);

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<CacheFailure>());
      verifyNever(() => mockDio.get<Map<String, dynamic>>(any()));
    });
  });
}
