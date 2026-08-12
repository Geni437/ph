import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/community_testimony.dart';
import '../../domain/entities/testimony.dart';
import '../../domain/repositories/testimony_tracker_repository.dart';
import '../datasources/testimony_tracker_remote_datasource.dart';

part 'testimony_tracker_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class TestimonyTrackerRepositoryImpl implements TestimonyTrackerRepository {
  TestimonyTrackerRepositoryImpl(this._dataSource);

  final TestimonyTrackerRemoteDataSource? _dataSource;

  @override
  Future<Result<List<Testimony>>> getMyTestimonies(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyTestimonyRows(userId);
      return Result.success(rows.map(_testimonyFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<CommunityTestimony>>> getPublicTestimonies() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getPublicTestimonyRows();
      return Result.success(rows.map(_communityTestimonyFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<CommunityTestimony>>> getTestimoniesForReview() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getReviewTestimonyRows();
      return Result.success(rows.map(_communityTestimonyFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createTestimony({
    required String userId,
    required String description,
    required bool isPublic,
    String? title,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertTestimony(
        userId: userId,
        title: title,
        description: description,
        isPublic: isPublic,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateTestimony({
    required String id,
    required String description,
    required bool isPublic,
    String? title,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateTestimonyRow(
        id: id,
        title: title,
        description: description,
        isPublic: isPublic,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteTestimony(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteTestimonyRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> approveTestimony(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.approveTestimonyRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Testimony _testimonyFromRow(Map<String, dynamic> row) {
    return Testimony(
      id: row['id'] as String,
      title: row['title'] as String?,
      description: row['description'] as String,
      isPublic: row['is_public'] as bool,
      isApproved: row['is_approved'] as bool,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  CommunityTestimony _communityTestimonyFromRow(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    return CommunityTestimony(
      id: row['id'] as String,
      posterName: profile?['display_name'] as String? ?? 'Member',
      title: row['title'] as String?,
      description: row['description'] as String,
      isApproved: row['is_approved'] as bool,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

@riverpod
TestimonyTrackerRepository testimonyTrackerRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return TestimonyTrackerRepositoryImpl(
    client == null ? null : TestimonyTrackerRemoteDataSource(client),
  );
}
