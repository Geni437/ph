import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/growth_tracker/data/datasources/growth_tracker_remote_datasource.dart';
import 'package:kingdom_platform/features/growth_tracker/data/repositories/growth_tracker_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockGrowthTrackerRemoteDataSource extends Mock
    implements GrowthTrackerRemoteDataSource {}

void main() {
  group('GrowthTrackerRepositoryImpl (unconfigured — null datasource)', () {
    final repository = GrowthTrackerRepositoryImpl(null);

    test('getHabits returns a network Failure', () async {
      final result = await repository.getHabits();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyLogDates returns a network Failure', () async {
      final result = await repository.getMyLogDates('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('setCheckedIn returns a network Failure', () async {
      final result = await repository.setCheckedIn(
        userId: 'u1',
        habitId: 'h1',
        date: DateTime(2026, 8, 11),
        checked: true,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('GrowthTrackerRepositoryImpl (configured — mocked datasource)', () {
    late MockGrowthTrackerRemoteDataSource mockDataSource;
    late GrowthTrackerRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockGrowthTrackerRemoteDataSource();
      repository = GrowthTrackerRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getHabitRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getHabits();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful habit row into the domain entity', () async {
      when(() => mockDataSource.getHabitRows()).thenAnswer(
        (_) async => [
          {'id': 'h1', 'name': 'Bible Reading', 'description': null},
        ],
      );

      final result = await repository.getHabits();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.name, 'Bible Reading');
      expect(result.dataOrNull?.single.description, isNull);
    });

    test('maps successful log rows into HabitLogDate entities', () async {
      when(() => mockDataSource.getMyLogRows('u1')).thenAnswer(
        (_) async => [
          {'habit_id': 'h1', 'log_date': '2026-08-11'},
        ],
      );

      final result = await repository.getMyLogDates('u1');

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.habitId, 'h1');
      expect(result.dataOrNull?.single.date.year, 2026);
      expect(result.dataOrNull?.single.date.month, 8);
      expect(result.dataOrNull?.single.date.day, 11);
    });

    test('setCheckedIn(checked: true) calls insertCheckIn', () async {
      when(
        () => mockDataSource.insertCheckIn(
          userId: 'u1',
          habitId: 'h1',
          date: DateTime(2026, 8, 11),
        ),
      ).thenAnswer((_) async {});

      final result = await repository.setCheckedIn(
        userId: 'u1',
        habitId: 'h1',
        date: DateTime(2026, 8, 11),
        checked: true,
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.insertCheckIn(
          userId: 'u1',
          habitId: 'h1',
          date: DateTime(2026, 8, 11),
        ),
      ).called(1);
    });

    test('setCheckedIn(checked: false) calls deleteCheckIn', () async {
      when(
        () => mockDataSource.deleteCheckIn(
          userId: 'u1',
          habitId: 'h1',
          date: DateTime(2026, 8, 11),
        ),
      ).thenAnswer((_) async {});

      final result = await repository.setCheckedIn(
        userId: 'u1',
        habitId: 'h1',
        date: DateTime(2026, 8, 11),
        checked: false,
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.deleteCheckIn(
          userId: 'u1',
          habitId: 'h1',
          date: DateTime(2026, 8, 11),
        ),
      ).called(1);
    });
  });
}
