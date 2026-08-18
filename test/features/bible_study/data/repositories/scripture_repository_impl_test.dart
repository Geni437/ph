import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/bible_study/data/datasources/scripture_remote_datasource.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/scripture_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late ScriptureRepositoryImpl repository;

  setUp(() {
    mockDio = MockDio();
    repository = ScriptureRepositoryImpl(ScriptureRemoteDataSource(mockDio));
  });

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
}
