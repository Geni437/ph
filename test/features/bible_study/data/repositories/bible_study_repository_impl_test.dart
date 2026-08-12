import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/bible_study/data/datasources/bible_study_remote_datasource.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockBibleStudyRemoteDataSource extends Mock
    implements BibleStudyRemoteDataSource {}

void main() {
  group('BibleStudyRepositoryImpl (unconfigured — null datasource)', () {
    final repository = BibleStudyRepositoryImpl(null);

    test('getCourses returns a network Failure', () async {
      final result = await repository.getCourses();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getLessons returns a network Failure', () async {
      final result = await repository.getLessons();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyCompletedLessonIds returns a network Failure', () async {
      final result = await repository.getMyCompletedLessonIds('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('setLessonCompleted returns a network Failure', () async {
      final result = await repository.setLessonCompleted(
        userId: 'u1',
        lessonId: 'l1',
        completed: true,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('BibleStudyRepositoryImpl (configured — mocked datasource)', () {
    late MockBibleStudyRemoteDataSource mockDataSource;
    late BibleStudyRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockBibleStudyRemoteDataSource();
      repository = BibleStudyRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getCourseRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getCourses();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful course row into the domain entity', () async {
      when(() => mockDataSource.getCourseRows()).thenAnswer(
        (_) async => [
          {'id': 'c1', 'title': 'Foundations of Faith', 'description': null},
        ],
      );

      final result = await repository.getCourses();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.title, 'Foundations of Faith');
      expect(result.dataOrNull?.single.description, isNull);
    });

    test('maps a successful lesson row into the domain entity', () async {
      when(() => mockDataSource.getLessonRows()).thenAnswer(
        (_) async => [
          {
            'id': 'l1',
            'course_id': 'c1',
            'title': 'Who Is God?',
            'body': 'God is the eternal Creator.',
            'sort_order': 0,
            'scripture_reference': 'Genesis 1:1',
          },
        ],
      );

      final result = await repository.getLessons();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.courseId, 'c1');
      expect(result.dataOrNull?.single.scriptureReference, 'Genesis 1:1');
    });

    test(
      'maps completion rows into a set of completed lesson ids',
      () async {
        when(() => mockDataSource.getMyCompletionRows('u1')).thenAnswer(
          (_) async => [
            {'lesson_id': 'l1'},
            {'lesson_id': 'l2'},
          ],
        );

        final result = await repository.getMyCompletedLessonIds('u1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, {'l1', 'l2'});
      },
    );

    test('setLessonCompleted(completed: true) calls insertCompletion', () async {
      when(
        () => mockDataSource.insertCompletion(userId: 'u1', lessonId: 'l1'),
      ).thenAnswer((_) async {});

      final result = await repository.setLessonCompleted(
        userId: 'u1',
        lessonId: 'l1',
        completed: true,
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.insertCompletion(userId: 'u1', lessonId: 'l1'),
      ).called(1);
    });

    test(
      'setLessonCompleted(completed: false) calls deleteCompletion',
      () async {
        when(
          () => mockDataSource.deleteCompletion(userId: 'u1', lessonId: 'l1'),
        ).thenAnswer((_) async {});

        final result = await repository.setLessonCompleted(
          userId: 'u1',
          lessonId: 'l1',
          completed: false,
        );

        expect(result.isSuccess, isTrue);
        verify(
          () => mockDataSource.deleteCompletion(userId: 'u1', lessonId: 'l1'),
        ).called(1);
      },
    );
  });
}
