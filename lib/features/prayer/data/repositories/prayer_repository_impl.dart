import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/admin_prayer_request.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_wall_post.dart';
import '../../domain/repositories/prayer_repository.dart';
import '../datasources/prayer_remote_datasource.dart';

part 'prayer_repository_impl.g.dart';

const Failure _notConfigured = Failure.network(message: 'Backend is not configured.');
const int maxPrayerLength = 2000;

class PrayerRepositoryImpl implements PrayerRepository {
  PrayerRepositoryImpl(this._dataSource);

  final PrayerRemoteDataSource? _dataSource;

  Future<Result<T>> _run<T>(Future<T> Function(PrayerRemoteDataSource ds) body) async {
    final PrayerRemoteDataSource? ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfigured);
    try {
      return Result.success(await body(ds));
    } on Failure catch (f) {
      return Result.failure(f);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> ask({
    required String userId,
    required String message,
    required bool isAnonymous,
    required bool shareOnWall,
  }) {
    final String text = message.trim();
    if (text.isEmpty) {
      return Future.value(const Result.failure(Failure.validation(message: 'Write your request first.')));
    }
    if (text.length > maxPrayerLength) {
      return Future.value(
        const Result.failure(Failure.validation(message: 'Keep your request under $maxPrayerLength characters.')),
      );
    }
    return _run(
      (ds) => ds.insertRequest({
        'user_id': userId,
        'message': text,
        'is_anonymous': isAnonymous,
        'share_on_wall': shareOnWall,
      }),
    );
  }

  @override
  Future<Result<List<PrayerRequest>>> myRequests(String userId) => _run((ds) async {
    final rows = await ds.myRequestRows(userId);
    final Map<String, int> counts = await ds.prayedCounts([for (final r in rows) r['id'] as String]);
    return [for (final r in rows) prayerRequestFromRow(r, prayedCount: counts[r['id']] ?? 0)];
  });

  @override
  Future<Result<void>> withdraw(String id) => _run((ds) async {
    if (await ds.deleteRequest(id) == 0) {
      throw const Failure.validation(message: 'This request was already answered, so it stays.');
    }
  });

  @override
  Future<Result<List<PrayerWallPost>>> wall({int limit = 30, DateTime? before}) => _run((ds) async {
    final rows = await ds.wallRows(limit: limit, before: before);
    return [
      for (final r in rows)
        PrayerWallPost(
          id: r['id'] as String,
          message: r['message'] as String,
          createdAt: DateTime.parse(r['created_at'] as String).toLocal(),
          status: PrayerStatus.fromDb(r['status'] as String?),
          displayName: r['display_name'] as String?,
          prayedCount: (r['prayed_count'] as num?)?.toInt() ?? 0,
          iPrayed: r['i_prayed'] as bool? ?? false,
          isMine: r['is_mine'] as bool? ?? false,
        ),
    ];
  });

  @override
  Future<Result<void>> setPrayed(String requestId, String userId, {required bool prayed}) => _run((ds) async {
    if (!prayed) return ds.deletePrayer(requestId, userId);
    try {
      await ds.insertPrayer(requestId, userId);
    } on PostgrestException catch (e) {
      if (e.code != '23505') rethrow; // already prayed: nothing to do
    }
  });

  @override
  Future<Result<List<AdminPrayerRequest>>> allRequests() => _run((ds) async {
    final rows = await ds.allRequestRows();
    final Map<String, int> counts = await ds.prayedCounts([for (final r in rows) r['id'] as String]);
    return [
      for (final r in rows)
        AdminPrayerRequest(
          request: prayerRequestFromRow(r, prayedCount: counts[r['id']] ?? 0),
          askerName: (r['asker'] as Map<String, dynamic>?)?['display_name'] as String?,
          askerPhone: (r['asker'] as Map<String, dynamic>?)?['phone'] as String?,
        ),
    ];
  });

  @override
  Future<Result<void>> reply(String id, String reply, String adminId) => _run(
    (ds) => ds.updateRequest(id, {
      'admin_reply': reply.trim().isEmpty ? null : reply.trim(),
      'replied_at': DateTime.now().toUtc().toIso8601String(),
      'replied_by': adminId,
    }),
  );

  @override
  Future<Result<void>> setStatus(String id, PrayerStatus status) => _run(
    (ds) => ds.updateRequest(id, {
      'status': status.name,
      'answered_at': status == PrayerStatus.answered ? DateTime.now().toUtc().toIso8601String() : null,
    }),
  );

  @override
  Future<Result<void>> setWallHidden(String id, {required bool hidden}) =>
      _run((ds) => ds.updateRequest(id, {'wall_hidden': hidden}));
}

PrayerRequest prayerRequestFromRow(Map<String, dynamic> r, {int prayedCount = 0}) {
  DateTime? time(String key) => r[key] == null ? null : DateTime.parse(r[key] as String).toLocal();
  return PrayerRequest(
    id: r['id'] as String,
    message: r['message'] as String,
    createdAt: time('created_at')!,
    isAnonymous: r['is_anonymous'] as bool? ?? false,
    shareOnWall: r['share_on_wall'] as bool? ?? false,
    wallHidden: r['wall_hidden'] as bool? ?? false,
    status: PrayerStatus.fromDb(r['status'] as String?),
    adminReply: r['admin_reply'] as String?,
    repliedAt: time('replied_at'),
    answeredAt: time('answered_at'),
    prayedCount: prayedCount,
  );
}

@riverpod
PrayerRepository prayerRepository(Ref ref) {
  final SupabaseClient? client = ref.watch(supabaseClientProvider);
  return PrayerRepositoryImpl(client == null ? null : PrayerRemoteDataSource(client));
}
