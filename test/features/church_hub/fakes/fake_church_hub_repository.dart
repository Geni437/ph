import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/announcement.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/daily_content.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/event_summary.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/featured_sermon.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/live_stream_status.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/live_tv_program.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/prayer_focus.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/service_time.dart';
import 'package:kingdom_platform/features/church_hub/domain/repositories/church_hub_repository.dart';

final DailyContent testVerse = DailyContent(
  id: 'd1',
  kind: DailyContentKind.verse,
  contentDate: DateTime(2026),
  body: 'For God so loved the world...',
  reference: 'John 3:16',
);

final DailyContent testDeclaration = DailyContent(
  id: 'd2',
  kind: DailyContentKind.declaration,
  contentDate: DateTime(2026, 1, 2),
  body: 'I declare breakthrough over my household this week.',
);

final Announcement testAnnouncement = Announcement(
  id: 'a1',
  title: 'Potluck Sunday',
  body: 'Bring a dish to share after service.',
  isPinned: true,
  publishedAt: DateTime(2026),
);

final PrayerFocus testPrayerFocus = PrayerFocus(
  id: 'p1',
  weekStart: DateTime(2026, 1, 5),
  title: 'A Week of Thanksgiving',
  body: 'Let us give thanks in all circumstances.',
);

final EventSummary testEventSummary = EventSummary(
  id: 'e1',
  title: 'Youth Night',
  startsAt: DateTime(2026, 1, 10),
);

const ServiceTime testServiceTime = ServiceTime(
  id: 's1',
  label: 'Sunday Worship',
  dayOfWeek: 0,
  startTime: '09:00:00',
  location: 'Main Sanctuary',
);

const LiveTvProgram testLiveTvProgram = LiveTvProgram(
  id: 'ltv1',
  title: 'Sunday Service',
  dayOfWeek: 0,
  startTime: '09:00:00',
  isLive: true,
);

/// Hand-written test double — lets each test decide success/failure per
/// method without a mocking framework, the same pattern used by
/// `FakeAuthRepository` in Phase 1.
class FakeChurchHubRepository implements ChurchHubRepository {
  FakeChurchHubRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<DailyContent> allDailyContentToReturn = [testVerse];
  ({String? id, Map<String, dynamic> data})? lastSaveArgs;
  String? lastDeletedAnnouncementId;
  String? lastDeletedDailyContentId;
  String? lastDeletedPrayerFocusId;
  String? lastDeletedServiceTimeId;
  String? lastDeletedLiveTvProgramId;
  Map<String, dynamic>? lastLiveStreamStatusUpdate;

  @override
  Future<Result<DailyContent?>> getDailyVerse() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(testVerse);
  }

  @override
  Future<Result<DailyContent?>> getDailyDeclaration() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<Announcement>>> getAnnouncements() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testAnnouncement]);
  }

  @override
  Future<Result<List<ServiceTime>>> getServiceTimes() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([]);
  }

  @override
  Future<Result<List<EventSummary>>> getUpcomingEvents() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testEventSummary]);
  }

  @override
  Future<Result<FeaturedSermon?>> getFeaturedSermon() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<PrayerFocus?>> getPrayerFocus() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<LiveStreamStatus>> getLiveStreamStatus() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(LiveStreamStatus(isLive: false));
  }

  @override
  Future<Result<List<Announcement>>> getAllAnnouncements() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testAnnouncement]);
  }

  @override
  Future<Result<void>> createAnnouncement(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateAnnouncement(
    String announcementId,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: announcementId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteAnnouncement(String announcementId) async {
    lastDeletedAnnouncementId = announcementId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<DailyContent>>> getAllDailyContent() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(allDailyContentToReturn);
  }

  @override
  Future<Result<void>> createDailyContent(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateDailyContent(
    String id,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: id, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteDailyContent(String id) async {
    lastDeletedDailyContentId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<PrayerFocus>>> getAllPrayerFocus() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testPrayerFocus]);
  }

  @override
  Future<Result<void>> createPrayerFocus(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updatePrayerFocus(
    String id,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: id, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deletePrayerFocus(String id) async {
    lastDeletedPrayerFocusId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<ServiceTime>>> getAllServiceTimes() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testServiceTime]);
  }

  @override
  Future<Result<void>> createServiceTime(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateServiceTime(
    String id,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: id, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteServiceTime(String id) async {
    lastDeletedServiceTimeId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateLiveStreamStatus(Map<String, dynamic> data) async {
    lastLiveStreamStatusUpdate = data;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<List<LiveTvProgram>>> getLiveTvPrograms() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([]);
  }

  @override
  Future<Result<List<LiveTvProgram>>> getAllLiveTvPrograms() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testLiveTvProgram]);
  }

  @override
  Future<Result<void>> createLiveTvProgram(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateLiveTvProgram(
    String id,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: id, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteLiveTvProgram(String id) async {
    lastDeletedLiveTvProgramId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
