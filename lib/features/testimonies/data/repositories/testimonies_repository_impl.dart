import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/testimony.dart';
import '../../domain/repositories/testimonies_repository.dart';
import '../datasources/testimonies_remote_datasource.dart';

part 'testimonies_repository_impl.g.dart';

const Failure _notConfigured = Failure.network(message: 'Backend is not configured.');

class TestimoniesRepositoryImpl implements TestimoniesRepository {
  TestimoniesRepositoryImpl(this._dataSource);

  final TestimoniesRemoteDataSource? _dataSource;

  Future<Result<T>> _run<T>(Future<T> Function(TestimoniesRemoteDataSource ds) body) async {
    final TestimoniesRemoteDataSource? ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfigured);
    try {
      return Result.success(await body(ds));
    } on Failure catch (f) {
      return Result.failure(f);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Testimony _withCounts(Map<String, dynamic> row, Map<String, ReactionCount> counts) {
    final ReactionCount? c = counts[row['id']];
    return testimonyFromRow(row).copyWith(
      hearts: c?.hearts ?? 0,
      thumbs: c?.thumbs ?? 0,
      myReaction: ReactionKind.fromDb(c?.mine),
    );
  }

  @override
  Future<Result<List<Testimony>>> published({int limit = 30}) => _run((ds) async {
    final rows = await ds.publishedRows(limit: limit);
    final counts = await ds.counts([for (final r in rows) r['id'] as String]);
    return [for (final r in rows) _withCounts(r, counts)];
  });

  @override
  Future<Result<Testimony?>> testimony(String id) => _run((ds) async {
    final Map<String, dynamic>? row = await ds.row(id);
    if (row == null) return null;
    return _withCounts(row, await ds.counts([id]));
  });

  @override
  Future<Result<void>> react(String testimonyId, String userId, ReactionKind? kind) => _run((ds) async {
    if (kind == null) return ds.deleteReaction(testimonyId, userId);
    try {
      await ds.upsertReaction({'testimony_id': testimonyId, 'user_id': userId, 'kind': kind.dbValue});
    } on PostgrestException catch (e) {
      if (e.code != '23505') rethrow; // a second tap raced the first: same answer
    }
  });

  @override
  Future<Result<List<Testimony>>> all() => _run((ds) async {
    final rows = await ds.allRows();
    return [
      for (final r in rows)
        () {
          final List<dynamic> reactions = r['testimony_reactions'] as List<dynamic>? ?? const [];
          return testimonyFromRow(r).copyWith(
            hearts: reactions.where((x) => (x as Map)['kind'] == 'heart').length,
            thumbs: reactions.where((x) => (x as Map)['kind'] == 'thumbs_up').length,
          );
        }(),
    ];
  });

  @override
  Future<Result<void>> save(TestimonyDraft draft, {String? authorId}) {
    final String title = draft.title.trim();
    final String story = draft.story.trim();
    final String? image = draft.imageUrl?.trim();
    Failure? problem;
    if (title.isEmpty) {
      problem = const Failure.validation(message: 'Give the testimony a title.');
    } else if (title.length > maxTestimonyTitle) {
      problem = const Failure.validation(message: 'Keep the title under $maxTestimonyTitle characters.');
    } else if (story.isEmpty) {
      problem = const Failure.validation(message: 'Write the testimony first.');
    } else if (story.length > maxTestimonyStory) {
      problem = const Failure.validation(message: 'Keep the story under $maxTestimonyStory characters.');
    }
    if (problem != null) return Future.value(Result.failure(problem));
    final Map<String, dynamic> row = {
      'title': title,
      'description': story,
      'image_url': image == null || image.isEmpty ? null : image,
      'is_published': draft.isPublished,
    };
    final String? id = draft.id;
    return _run(
      (ds) => id == null ? ds.insertTestimony({...row, if (authorId != null) 'user_id': authorId}) : ds.updateTestimony(id, row),
    );
  }

  @override
  Future<Result<void>> delete(String id) => _run((ds) => ds.deleteTestimony(id));

  @override
  Future<Result<void>> setPublished(String id, {required bool published}) =>
      _run((ds) => ds.updateTestimony(id, {'is_published': published}));
}

Testimony testimonyFromRow(Map<String, dynamic> r) => Testimony(
  id: r['id'] as String,
  title: r['title'] as String? ?? '',
  story: r['description'] as String? ?? '',
  createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
  imageUrl: r['image_url'] as String?,
  isPublished: r['is_published'] as bool? ?? false,
);

@riverpod
TestimoniesRepository testimoniesRepository(Ref ref) {
  final SupabaseClient? client = ref.watch(supabaseClientProvider);
  return TestimoniesRepositoryImpl(client == null ? null : TestimoniesRemoteDataSource(client));
}
