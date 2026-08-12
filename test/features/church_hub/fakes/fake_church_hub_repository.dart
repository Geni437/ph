import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/announcement.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/daily_content.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/event_summary.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/featured_sermon.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/live_stream_status.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/prayer_focus.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/service_time.dart';
import 'package:kingdom_platform/features/church_hub/domain/repositories/church_hub_repository.dart';

final DailyContent testVerse = DailyContent(
  kind: DailyContentKind.verse,
  contentDate: DateTime(2026),
  body: 'For God so loved the world...',
  reference: 'John 3:16',
);

final Announcement testAnnouncement = Announcement(
  id: 'a1',
  title: 'Potluck Sunday',
  body: 'Bring a dish to share after service.',
  isPinned: true,
  publishedAt: DateTime(2026),
);

/// Hand-written test double — lets each test decide success/failure per
/// method without a mocking framework, the same pattern used by
/// `FakeAuthRepository` in Phase 1.
class FakeChurchHubRepository implements ChurchHubRepository {
  FakeChurchHubRepository({this.failureToReturn});

  Failure? failureToReturn;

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
    return const Result.success([]);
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
}
