import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/admin_dream_entry.dart';
import '../../domain/entities/dream_entry.dart';
import '../../domain/entities/dream_mood.dart';
import '../../domain/entities/dream_tag.dart';
import '../../domain/repositories/dream_journal_repository.dart';
import '../datasources/dream_journal_remote_datasource.dart';

part 'dream_journal_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class DreamJournalRepositoryImpl implements DreamJournalRepository {
  DreamJournalRepositoryImpl(this._dataSource);

  final DreamJournalRemoteDataSource? _dataSource;

  @override
  Future<Result<List<DreamTag>>> getTags() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getTagRows();
      return Result.success(rows.map(_dreamTagFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<DreamEntry>>> getMyEntries(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyEntryRows(userId);
      return Result.success(rows.map(_dreamEntryFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createEntry({
    required String userId,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertEntry(
        userId: userId,
        title: title,
        description: description,
        dreamDate: dreamDate,
        mood: mood?.raw,
        interpretationNotes: interpretationNotes,
        tagId: tagId,
        isShared: isShared,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateEntry({
    required String id,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    DreamMood? mood,
    String? interpretationNotes,
    String? tagId,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateEntryRow(
        id: id,
        title: title,
        description: description,
        dreamDate: dreamDate,
        mood: mood?.raw,
        interpretationNotes: interpretationNotes,
        tagId: tagId,
        isShared: isShared,
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteEntry(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteEntryRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<AdminDreamEntry>>> getSharedEntriesForReview() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getSharedEntryRows();
      return Result.success(rows.map(_adminDreamEntryFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> submitInterpretationReply({
    required String id,
    required String reply,
    required String repliedBy,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateReply(id: id, reply: reply, repliedBy: repliedBy);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  DreamTag _dreamTagFromRow(Map<String, dynamic> row) {
    return DreamTag(id: row['id'] as String, name: row['name'] as String);
  }

  DreamEntry _dreamEntryFromRow(Map<String, dynamic> row) {
    final tag = row['dream_tags'] as Map<String, dynamic>?;
    final String? mood = row['mood'] as String?;
    final String? repliedAt = row['replied_at'] as String?;
    return DreamEntry(
      id: row['id'] as String,
      title: row['title'] as String?,
      description: row['description'] as String,
      dreamDate: DateTime.parse(row['dream_date'] as String),
      mood: mood == null ? null : DreamMood.fromRaw(mood),
      interpretationNotes: row['interpretation_notes'] as String?,
      tagId: row['tag_id'] as String?,
      tagName: tag?['name'] as String?,
      isShared: row['is_shared'] as bool,
      interpretationReply: row['interpretation_reply'] as String?,
      repliedAt: repliedAt == null ? null : DateTime.parse(repliedAt),
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  AdminDreamEntry _adminDreamEntryFromRow(Map<String, dynamic> row) {
    final profile = row['profiles'] as Map<String, dynamic>?;
    final tag = row['dream_tags'] as Map<String, dynamic>?;
    final String? mood = row['mood'] as String?;
    return AdminDreamEntry(
      id: row['id'] as String,
      requesterName: profile?['display_name'] as String? ?? 'Member',
      title: row['title'] as String?,
      description: row['description'] as String,
      dreamDate: DateTime.parse(row['dream_date'] as String),
      mood: mood == null ? null : DreamMood.fromRaw(mood),
      tagName: tag?['name'] as String?,
      interpretationReply: row['interpretation_reply'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

@riverpod
DreamJournalRepository dreamJournalRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return DreamJournalRepositoryImpl(
    client == null ? null : DreamJournalRemoteDataSource(client),
  );
}
