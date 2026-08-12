import '../../../../core/error/result.dart';
import '../entities/announcement.dart';
import '../entities/daily_content.dart';
import '../entities/event_summary.dart';
import '../entities/featured_sermon.dart';
import '../entities/live_stream_status.dart';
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
}
