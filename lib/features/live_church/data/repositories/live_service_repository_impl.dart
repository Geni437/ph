import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/live_chat_message.dart';
import '../../domain/entities/service_note.dart';
import '../../domain/repositories/live_service_repository.dart';
import '../datasources/live_service_remote_datasource.dart';

part 'live_service_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(message: 'Backend is not configured.');

class LiveServiceRepositoryImpl implements LiveServiceRepository {
  LiveServiceRepositoryImpl(this._dataSource);

  final LiveServiceRemoteDataSource? _dataSource;

  @override
  Stream<List<LiveChatMessage>> watchChat(String segmentId) {
    final ds = _dataSource;
    if (ds == null) return Stream.error(_notConfiguredFailure);
    // The query returns the newest messages; show them oldest first. Hidden
    // messages are filtered again here because a realtime update can deliver
    // a row an admin has just hidden.
    return ds
        .watchChatRows(segmentId)
        .map(
          (rows) =>
              rows.where((row) => row['hidden_at'] == null).map(_messageFromRow).toList()
                ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
        )
        .handleError((Object e) => throw ExceptionMapper.toFailure(e));
  }

  @override
  Future<Result<void>> sendChatMessage({required String segmentId, required String body}) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertChatMessage(segmentId: segmentId, body: body);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<ServiceNote?>> getNoteForSegment({required String userId, required String segmentId}) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getNoteRowForSegment(userId: userId, segmentId: segmentId);
      return Result.success(row == null ? null : _noteFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<ServiceNote>> saveNoteForSegment({
    required String userId,
    required String segmentId,
    required String title,
    required DateTime? serviceDate,
    required String noteText,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.upsertNoteForSegment(
        userId: userId,
        segmentId: segmentId,
        title: title,
        serviceDate: serviceDate,
        noteText: noteText,
      );
      return Result.success(_noteFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<ServiceNote>>> getMyNotes(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyNoteRows(userId);
      return Result.success(rows.map(_noteFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteNote(String noteId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteNoteRow(noteId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  LiveChatMessage _messageFromRow(Map<String, dynamic> row) => LiveChatMessage(
    id: row['id'] as String,
    segmentId: row['segment_id'] as String,
    userId: row['user_id'] as String,
    authorName: (row['author_name'] as String?)?.trim().isNotEmpty == true ? row['author_name'] as String : 'Member',
    body: row['body'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
  );

  ServiceNote _noteFromRow(Map<String, dynamic> row) {
    final String? serviceDate = row['service_date'] as String?;
    return ServiceNote(
      id: row['id'] as String,
      title: row['title'] as String? ?? '',
      noteText: row['note_text'] as String? ?? '',
      updatedAt: DateTime.parse(row['updated_at'] as String),
      segmentId: row['segment_id'] as String?,
      sermonId: row['sermon_id'] as String?,
      serviceDate: serviceDate == null ? null : DateTime.parse(serviceDate),
    );
  }
}

@riverpod
LiveServiceRepository liveServiceRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return LiveServiceRepositoryImpl(client == null ? null : LiveServiceRemoteDataSource(client));
}
