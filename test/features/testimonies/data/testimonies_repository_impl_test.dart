import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/testimonies/data/datasources/testimonies_remote_datasource.dart';
import 'package:kingdom_platform/features/testimonies/data/repositories/testimonies_repository_impl.dart';
import 'package:kingdom_platform/features/testimonies/domain/entities/testimony.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockTestimoniesRemoteDataSource extends Mock implements TestimoniesRemoteDataSource {}

Map<String, dynamic> _row({String id = 't1', bool published = true}) => {
  'id': id,
  'title': 'Healed after 11 years',
  'description': 'God healed my stomach.',
  'image_url': 'https://example.test/t1.jpg',
  'is_published': published,
  'created_at': '2026-12-15T10:00:00Z',
};

final Testimony _t = Testimony(id: 't1', title: 'T', story: 'S', createdAt: DateTime(2026), hearts: 3, thumbs: 1);

void main() {
  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  test('null datasource → NetworkFailure', () async {
    final TestimoniesRepositoryImpl repo = TestimoniesRepositoryImpl(null);
    expect((await repo.published()).failureOrNull, isA<NetworkFailure>());
    expect((await repo.testimony('t1')).failureOrNull, isA<NetworkFailure>());
    expect((await repo.react('t1', 'u1', ReactionKind.heart)).failureOrNull, isA<NetworkFailure>());
    expect((await repo.all()).failureOrNull, isA<NetworkFailure>());
  });

  group('with a datasource', () {
    late MockTestimoniesRemoteDataSource ds;
    late TestimoniesRepositoryImpl repo;

    setUp(() {
      ds = MockTestimoniesRemoteDataSource();
      repo = TestimoniesRepositoryImpl(ds);
    });

    test('a row maps counts and my reaction', () async {
      when(() => ds.publishedRows(limit: 30)).thenAnswer((_) async => [_row()]);
      when(() => ds.counts(['t1'])).thenAnswer((_) async => {'t1': (hearts: 5, thumbs: 2, mine: 'thumbs_up')});
      final Testimony t = (await repo.published()).dataOrNull!.single;
      expect((t.title, t.story, t.imageUrl, t.hearts, t.thumbs, t.myReaction),
          ('Healed after 11 years', 'God healed my stomach.', 'https://example.test/t1.jpg', 5, 2, ReactionKind.thumbsUp));
    });

    test('reacting sends the kind', () async {
      when(() => ds.upsertReaction(any())).thenAnswer((_) async {});
      await repo.react('t1', 'u1', ReactionKind.heart);
      verify(() => ds.upsertReaction({'testimony_id': 't1', 'user_id': 'u1', 'kind': 'heart'})).called(1);
    });

    test('taking a reaction back deletes it', () async {
      when(() => ds.deleteReaction('t1', 'u1')).thenAnswer((_) async {});
      final result = await repo.react('t1', 'u1', null);
      expect(result.isSuccess, isTrue);
      verify(() => ds.deleteReaction('t1', 'u1')).called(1);
    });

    test('reacting twice is harmless', () async {
      when(() => ds.upsertReaction(any())).thenThrow(const PostgrestException(message: 'duplicate', code: '23505'));
      expect((await repo.react('t1', 'u1', ReactionKind.heart)).isSuccess, isTrue);
    });

    test('a blank title is refused', () async {
      final result = await repo.save(const TestimonyDraft(title: '  ', story: 'x'));
      expect(result.failureOrNull, const Failure.validation(message: 'Give the testimony a title.'));
      verifyNever(() => ds.insertTestimony(any()));
    });

    test('a blank story is refused', () async {
      final result = await repo.save(const TestimonyDraft(title: 'T', story: ' '));
      expect(result.failureOrNull, const Failure.validation(message: 'Write the testimony first.'));
    });

    test('a new testimony is saved trimmed with its author', () async {
      when(() => ds.insertTestimony(any())).thenAnswer((_) async {});
      await repo.save(const TestimonyDraft(title: ' Healed ', story: ' Story ', imageUrl: ' ', isPublished: true), authorId: 'p1');
      final Map<String, dynamic> row = verify(() => ds.insertTestimony(captureAny())).captured.single as Map<String, dynamic>;
      expect(row, {'title': 'Healed', 'description': 'Story', 'image_url': null, 'is_published': true, 'user_id': 'p1'});
    });

    test('the admin list counts reactions on drafts too', () async {
      when(() => ds.allRows()).thenAnswer((_) async => [
        {
          ..._row(published: false),
          'testimony_reactions': [
            {'kind': 'heart'},
            {'kind': 'heart'},
            {'kind': 'thumbs_up'},
          ],
        },
      ]);
      final Testimony t = (await repo.all()).dataOrNull!.single;
      expect((t.hearts, t.thumbs, t.isPublished), (2, 1, false));
    });
  });

  group('withReaction', () {
    test('adding a heart', () {
      final Testimony t = _t.withReaction(ReactionKind.heart);
      expect((t.hearts, t.thumbs, t.myReaction), (4, 1, ReactionKind.heart));
    });

    test('switching moves one count across', () {
      final Testimony t = _t.copyWith(myReaction: ReactionKind.heart).withReaction(ReactionKind.thumbsUp);
      expect((t.hearts, t.thumbs, t.myReaction), (2, 2, ReactionKind.thumbsUp));
    });

    test('taking it back', () {
      final Testimony t = _t.copyWith(myReaction: ReactionKind.thumbsUp).withReaction(null);
      expect((t.hearts, t.thumbs, t.myReaction), (3, 0, null));
    });
  });
}
