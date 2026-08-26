import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/entities/daily_content.dart';
import '../../domain/entities/event_summary.dart';
import '../../domain/entities/featured_sermon.dart';
import '../../domain/entities/live_stream_status.dart';
import '../../domain/entities/live_tv_program.dart';
import '../../domain/entities/prayer_focus.dart';
import '../../domain/entities/service_time.dart';
import '../../domain/repositories/church_hub_repository.dart';
import '../datasources/church_hub_remote_datasource.dart';

part 'church_hub_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class ChurchHubRepositoryImpl implements ChurchHubRepository {
  ChurchHubRepositoryImpl(this._dataSource);

  final ChurchHubRemoteDataSource? _dataSource;

  @override
  Future<Result<DailyContent?>> getDailyVerse() =>
      _fetchDailyContent(DailyContentKind.verse);

  @override
  Future<Result<DailyContent?>> getDailyDeclaration() =>
      _fetchDailyContent(DailyContentKind.declaration);

  Future<Result<DailyContent?>> _fetchDailyContent(
    DailyContentKind kind,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getDailyContentRow(kind.name);
      return Result.success(row == null ? null : _dailyContentFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Announcement>>> getAnnouncements() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAnnouncementRows();
      return Result.success(rows.map(_announcementFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<ServiceTime>>> getServiceTimes() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getServiceTimeRows();
      return Result.success(rows.map(_serviceTimeFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<EventSummary>>> getUpcomingEvents() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getUpcomingEventRows();
      return Result.success(rows.map(_eventSummaryFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<FeaturedSermon?>> getFeaturedSermon() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getFeaturedSermonRow();
      return Result.success(row == null ? null : _featuredSermonFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<PrayerFocus?>> getPrayerFocus() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getPrayerFocusRow();
      return Result.success(row == null ? null : _prayerFocusFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<LiveStreamStatus>> getLiveStreamStatus() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.getLiveStreamStatusRow();
      return Result.success(_liveStreamStatusFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Announcement>>> getAllAnnouncements() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllAnnouncementRows();
      return Result.success(rows.map(_announcementFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createAnnouncement(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertAnnouncement(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateAnnouncement(
    String announcementId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateAnnouncementRow(announcementId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteAnnouncement(String announcementId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteAnnouncementRow(announcementId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<DailyContent>>> getAllDailyContent() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllDailyContentRows();
      return Result.success(rows.map(_dailyContentFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createDailyContent(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertDailyContent(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateDailyContent(
    String id,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateDailyContentRow(id, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteDailyContent(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteDailyContentRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<PrayerFocus>>> getAllPrayerFocus() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllPrayerFocusRows();
      return Result.success(rows.map(_prayerFocusFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createPrayerFocus(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertPrayerFocus(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updatePrayerFocus(
    String id,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updatePrayerFocusRow(id, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deletePrayerFocus(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deletePrayerFocusRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<ServiceTime>>> getAllServiceTimes() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllServiceTimeRows();
      return Result.success(rows.map(_serviceTimeFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createServiceTime(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertServiceTime(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateServiceTime(
    String id,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateServiceTimeRow(id, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteServiceTime(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteServiceTimeRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateLiveStreamStatus(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateLiveStreamStatusRow(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<LiveTvProgram>>> getLiveTvPrograms() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getLiveTvProgramRows();
      return Result.success(rows.map(_liveTvProgramFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<LiveTvProgram>>> getAllLiveTvPrograms() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllLiveTvProgramRows();
      return Result.success(rows.map(_liveTvProgramFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createLiveTvProgram(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertLiveTvProgram(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateLiveTvProgram(
    String id,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateLiveTvProgramRow(id, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteLiveTvProgram(String id) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteLiveTvProgramRow(id);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  DailyContent _dailyContentFromRow(Map<String, dynamic> row) {
    return DailyContent(
      id: row['id'] as String,
      kind: (row['kind'] as String) == 'verse'
          ? DailyContentKind.verse
          : DailyContentKind.declaration,
      contentDate: DateTime.parse(row['content_date'] as String),
      body: row['body'] as String,
      reference: row['reference'] as String?,
    );
  }

  Announcement _announcementFromRow(Map<String, dynamic> row) {
    return Announcement(
      id: row['id'] as String,
      title: row['title'] as String,
      body: row['body'] as String,
      isPinned: row['is_pinned'] as bool,
      publishedAt: DateTime.parse(row['published_at'] as String),
      imageUrl: row['image_url'] as String?,
      expiresAt: row['expires_at'] == null
          ? null
          : DateTime.parse(row['expires_at'] as String),
    );
  }

  ServiceTime _serviceTimeFromRow(Map<String, dynamic> row) {
    return ServiceTime(
      id: row['id'] as String,
      label: row['label'] as String,
      dayOfWeek: row['day_of_week'] as int,
      startTime: row['start_time'] as String,
      location: row['location'] as String?,
      isActive: row['is_active'] as bool? ?? true,
      sortOrder: row['sort_order'] as int? ?? 0,
    );
  }

  LiveTvProgram _liveTvProgramFromRow(Map<String, dynamic> row) {
    return LiveTvProgram(
      id: row['id'] as String,
      title: row['title'] as String,
      dayOfWeek: row['day_of_week'] as int,
      startTime: row['start_time'] as String,
      endTime: row['end_time'] as String?,
      isLive: row['is_live'] as bool? ?? false,
      description: row['description'] as String?,
      isActive: row['is_active'] as bool? ?? true,
      sortOrder: row['sort_order'] as int? ?? 0,
    );
  }

  EventSummary _eventSummaryFromRow(Map<String, dynamic> row) {
    return EventSummary(
      id: row['id'] as String,
      title: row['title'] as String,
      startsAt: DateTime.parse(row['starts_at'] as String),
      endsAt: row['ends_at'] == null
          ? null
          : DateTime.parse(row['ends_at'] as String),
      location: row['location'] as String?,
      imageUrl: row['image_url'] as String?,
    );
  }

  FeaturedSermon _featuredSermonFromRow(Map<String, dynamic> row) {
    return FeaturedSermon(
      id: row['id'] as String,
      title: row['title'] as String,
      publishedAt: DateTime.parse(row['published_at'] as String),
      speaker: row['speaker'] as String?,
      series: row['series'] as String?,
      thumbnailUrl: row['thumbnail_url'] as String?,
    );
  }

  PrayerFocus _prayerFocusFromRow(Map<String, dynamic> row) {
    return PrayerFocus(
      id: row['id'] as String,
      weekStart: DateTime.parse(row['week_start'] as String),
      title: row['title'] as String,
      body: row['body'] as String,
    );
  }

  LiveStreamStatus _liveStreamStatusFromRow(Map<String, dynamic> row) {
    return LiveStreamStatus(
      isLive: row['is_live'] as bool,
      title: row['title'] as String?,
      thumbnailUrl: row['thumbnail_url'] as String?,
      youtubeVideoId: row['youtube_video_id'] as String?,
      streamUrl: row['stream_url'] as String?,
    );
  }
}

@riverpod
ChurchHubRepository churchHubRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return ChurchHubRepositoryImpl(
    client == null ? null : ChurchHubRemoteDataSource(client),
  );
}
