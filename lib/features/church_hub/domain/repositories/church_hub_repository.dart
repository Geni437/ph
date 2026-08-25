import '../../../../core/error/result.dart';
import '../entities/announcement.dart';
import '../entities/daily_content.dart';
import '../entities/event_summary.dart';
import '../entities/featured_sermon.dart';
import '../entities/live_stream_status.dart';
import '../entities/live_tv_program.dart';
import '../entities/prayer_focus.dart';
import '../entities/service_time.dart';

/// Domain-owned contract for the Church Hub dashboard. One repository
/// rather than eight, since every method is "read one Supabase table" —
/// there's no independent business logic per concept that would justify
/// splitting these into separate repositories.
abstract class ChurchHubRepository {
  Future<Result<DailyContent?>> getDailyVerse();

  Future<Result<DailyContent?>> getDailyDeclaration();

  Future<Result<List<Announcement>>> getAnnouncements();

  Future<Result<List<ServiceTime>>> getServiceTimes();

  Future<Result<List<EventSummary>>> getUpcomingEvents();

  Future<Result<FeaturedSermon?>> getFeaturedSermon();

  Future<Result<PrayerFocus?>> getPrayerFocus();

  Future<Result<LiveStreamStatus>> getLiveStreamStatus();

  /// Admin authoring — every announcement regardless of expiry, unlike
  /// [getAnnouncements].
  Future<Result<List<Announcement>>> getAllAnnouncements();

  Future<Result<void>> createAnnouncement(Map<String, dynamic> data);

  Future<Result<void>> updateAnnouncement(
    String announcementId,
    Map<String, dynamic> data,
  );

  Future<Result<void>> deleteAnnouncement(String announcementId);

  /// Admin authoring — every daily-content entry (both kinds), unlike
  /// [getDailyVerse]/[getDailyDeclaration].
  Future<Result<List<DailyContent>>> getAllDailyContent();

  Future<Result<void>> createDailyContent(Map<String, dynamic> data);

  Future<Result<void>> updateDailyContent(String id, Map<String, dynamic> data);

  Future<Result<void>> deleteDailyContent(String id);

  /// Admin authoring — every weekly prayer focus, unlike [getPrayerFocus].
  Future<Result<List<PrayerFocus>>> getAllPrayerFocus();

  Future<Result<void>> createPrayerFocus(Map<String, dynamic> data);

  Future<Result<void>> updatePrayerFocus(String id, Map<String, dynamic> data);

  Future<Result<void>> deletePrayerFocus(String id);

  /// Admin authoring — every service time regardless of active state,
  /// unlike [getServiceTimes].
  Future<Result<List<ServiceTime>>> getAllServiceTimes();

  Future<Result<void>> createServiceTime(Map<String, dynamic> data);

  Future<Result<void>> updateServiceTime(String id, Map<String, dynamic> data);

  Future<Result<void>> deleteServiceTime(String id);

  /// `live_stream_status` is a singleton row — admin authoring only ever
  /// updates it, never creates or deletes.
  Future<Result<void>> updateLiveStreamStatus(Map<String, dynamic> data);

  /// Active slots only, ordered by day/time — Live TV's member-facing
  /// weekly program guide.
  Future<Result<List<LiveTvProgram>>> getLiveTvPrograms();

  /// Admin authoring — every program slot regardless of active state,
  /// unlike [getLiveTvPrograms].
  Future<Result<List<LiveTvProgram>>> getAllLiveTvPrograms();

  Future<Result<void>> createLiveTvProgram(Map<String, dynamic> data);

  Future<Result<void>> updateLiveTvProgram(String id, Map<String, dynamic> data);

  Future<Result<void>> deleteLiveTvProgram(String id);
}
