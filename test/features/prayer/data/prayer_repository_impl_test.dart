import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/prayer/data/datasources/prayer_remote_datasource.dart';
import 'package:kingdom_platform/features/prayer/data/repositories/prayer_repository_impl.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/admin_prayer_request.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/prayer_request.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/prayer_wall_post.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockPrayerRemoteDataSource extends Mock implements PrayerRemoteDataSource {}

Map<String, dynamic> _row({
  String id = 'r1',
  String status = 'pending',
  bool anonymous = false,
  bool wall = false,
  String? reply,
}) => {
  'id': id,
  'user_id': 'u1',
  'message': 'Pray for my mother',
  'is_anonymous': anonymous,
  'share_on_wall': wall,
  'wall_hidden': false,
  'status': status,
  'admin_reply': reply,
  'replied_at': reply == null ? null : '2026-12-15T11:00:00Z',
  'answered_at': null,
  'created_at': '2026-12-15T10:00:00Z',
};

void main() {
  group('unconfigured (null datasource)', () {
    final PrayerRepositoryImpl repo = PrayerRepositoryImpl(null);

    test('every call is a NetworkFailure', () async {
      expect((await repo.ask(userId: 'u1', message: 'x', isAnonymous: false, shareOnWall: false)).failureOrNull, isA<NetworkFailure>());
      expect((await repo.myRequests('u1')).failureOrNull, isA<NetworkFailure>());
      expect((await repo.wall()).failureOrNull, isA<NetworkFailure>());
      expect((await repo.allRequests()).failureOrNull, isA<NetworkFailure>());
    });
  });

  group('with a datasource', () {
    late MockPrayerRemoteDataSource ds;
    late PrayerRepositoryImpl repo;

    setUp(() {
      ds = MockPrayerRemoteDataSource();
      repo = PrayerRepositoryImpl(ds);
    });

    test('asking sends the trimmed message and both choices', () async {
      when(() => ds.insertRequest(any())).thenAnswer((_) async {});
      final result = await repo.ask(userId: 'u1', message: '  Healing for my son  ', isAnonymous: true, shareOnWall: true);
      expect(result.isSuccess, isTrue);
      verify(() => ds.insertRequest({'user_id': 'u1', 'message': 'Healing for my son', 'is_anonymous': true, 'share_on_wall': true})).called(1);
    });

    test('a blank request is refused before it is sent', () async {
      final result = await repo.ask(userId: 'u1', message: '   ', isAnonymous: false, shareOnWall: false);
      expect(result.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => ds.insertRequest(any()));
    });

    test('a wall row maps name, counts and my prayer', () async {
      when(() => ds.wallRows(limit: 30, before: null)).thenAnswer(
        (_) async => [
          {
            'id': 'r1',
            'message': 'Pray for my mother',
            'status': 'pending',
            'created_at': '2026-12-15T10:00:00Z',
            'display_name': null,
            'prayed_count': 3,
            'i_prayed': true,
            'is_mine': false,
          },
        ],
      );
      final PrayerWallPost post = (await repo.wall()).dataOrNull!.single;
      expect((post.displayName, post.prayedCount, post.iPrayed, post.status, post.isMine), (null, 3, true, PrayerStatus.pending, false));
      expect(post.createdAt, DateTime.utc(2026, 12, 15, 10).toLocal());
    });

    test('my requests carry their prayed count and the pastors reply', () async {
      when(() => ds.myRequestRows('u1')).thenAnswer((_) async => [_row(status: 'answered', wall: true, reply: 'We prayed with you'), _row(id: 'r2')]);
      when(() => ds.prayedCounts(['r1', 'r2'])).thenAnswer((_) async => {'r1': 2});
      final List<PrayerRequest> mine = (await repo.myRequests('u1')).dataOrNull!;
      expect(mine.first.status, PrayerStatus.answered);
      expect(mine.first.adminReply, 'We prayed with you');
      expect(mine.first.prayedCount, 2);
      expect(mine.last.prayedCount, 0);
    });

    test('withdrawing an answered request explains why', () async {
      when(() => ds.deleteRequest('r1')).thenAnswer((_) async => 0);
      final result = await repo.withdraw('r1');
      expect(result.failureOrNull, const Failure.validation(message: 'This request was already answered, so it stays.'));
    });

    test('withdrawing a pending request succeeds', () async {
      when(() => ds.deleteRequest('r1')).thenAnswer((_) async => 1);
      expect((await repo.withdraw('r1')).isSuccess, isTrue);
    });

    test('praying twice is harmless', () async {
      when(() => ds.insertPrayer('r1', 'u1')).thenThrow(const PostgrestException(message: 'duplicate key', code: '23505'));
      expect((await repo.setPrayed('r1', 'u1', prayed: true)).isSuccess, isTrue);
    });

    test('taking a prayer back deletes it', () async {
      when(() => ds.deletePrayer('r1', 'u1')).thenAnswer((_) async {});
      expect((await repo.setPrayed('r1', 'u1', prayed: false)).isSuccess, isTrue);
      verify(() => ds.deletePrayer('r1', 'u1')).called(1);
    });

    test('an admin row reads the asker even when anonymous', () async {
      when(() => ds.allRequestRows()).thenAnswer(
        (_) async => [
          {
            ..._row(anonymous: true, wall: true),
            'asker': {'display_name': 'Jane Doe', 'phone': '+264 81 555 0101'},
          },
        ],
      );
      when(() => ds.prayedCounts(['r1'])).thenAnswer((_) async => {'r1': 5});
      final AdminPrayerRequest row = (await repo.allRequests()).dataOrNull!.single;
      expect((row.askerName, row.askerPhone, row.request.isAnonymous, row.request.prayedCount), ('Jane Doe', '+264 81 555 0101', true, 5));
    });

    test('answering stamps answered_at; reopening clears it', () async {
      when(() => ds.updateRequest(any(), any())).thenAnswer((_) async {});
      await repo.setStatus('r1', PrayerStatus.answered);
      final Map<String, dynamic> answered = verify(() => ds.updateRequest('r1', captureAny())).captured.single as Map<String, dynamic>;
      expect(answered['status'], 'answered');
      expect(answered['answered_at'], isA<String>());
      await repo.setStatus('r1', PrayerStatus.pending);
      final Map<String, dynamic> reopened = verify(() => ds.updateRequest('r1', captureAny())).captured.single as Map<String, dynamic>;
      expect(reopened, {'status': 'pending', 'answered_at': null});
    });

    test('a reply records who wrote it and when', () async {
      when(() => ds.updateRequest(any(), any())).thenAnswer((_) async {});
      await repo.reply('r1', '  We prayed with you ', 'admin1');
      final Map<String, dynamic> sent = verify(() => ds.updateRequest('r1', captureAny())).captured.single as Map<String, dynamic>;
      expect(sent['admin_reply'], 'We prayed with you');
      expect(sent['replied_by'], 'admin1');
      expect(sent['replied_at'], isA<String>());
    });

    test('hiding a wall post', () async {
      when(() => ds.updateRequest(any(), any())).thenAnswer((_) async {});
      await repo.setWallHidden('r1', hidden: true);
      verify(() => ds.updateRequest('r1', {'wall_hidden': true})).called(1);
    });
  });
}
