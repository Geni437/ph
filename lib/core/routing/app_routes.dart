/// Route path constants. Centralized so a path never needs to be
/// hand-typed at more than one call site.
///
/// Trimmed to the 5-tab Prophet Lincoln Ministries redesign (Home,
/// Messages, Bible, Plans, Give) plus its three pushed screens (Live
/// Service, Offline Bibles, Devotion) and account access (Profile, pushed
/// from Home, not a tab). Routes for features outside design-handoff's
/// scope were removed here.
abstract final class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  // Messages (sermon/message library).
  static const String sermons = '/sermons';
  static const String mySermons = '/sermons/my';
  static String sermonDetail(String sermonId) => '/sermons/$sermonId';

  // Home + Live Service (pushed) + My Prophetic Seed 2026 (pushed).
  static const String live = '/live';
  static const String profile = '/profile';
  static const String propheticSeed = '/prophetic-seed';
  static const String prayer = '/prayer';
  static const String myPrayerRequests = '/prayer?tab=mine';
  static const String events = '/events';
  static const String myEvents = '/events?mine=1';
  static String eventDetail(String id) => '/events/$id';
  static const String testimonies = '/testimonies';
  static String testimonyDetail(String id) => '/testimonies/$id';

  /// Awaken Radio: listen live and the week's programme (pushed from Home).
  static const String radio = '/radio';

  // Bible (standalone reader) + Offline Bibles (pushed).
  static const String bible = '/bible';
  static String bibleBook(String book) => '/bible/${Uri.encodeComponent(book)}';
  static String bibleChapter(String book, int chapter) =>
      '/bible/${Uri.encodeComponent(book)}/$chapter';
  static const String offlineBibles = '/bible/offline';

  // Plans (Bible Study courses/lessons) + Devotion (pushed).
  static const String bibleStudy = '/bible-study';
  static String bibleStudyCourse(String courseId) => '/bible-study/$courseId';
  static String bibleStudyLesson(String courseId, String lessonId) =>
      '/bible-study/$courseId/$lessonId';
  static String bibleStudyScripture(String courseId, String lessonId) =>
      '/bible-study/$courseId/$lessonId/scripture';

  // Give.
  static const String giving = '/giving';
  static const String givingHistory = '/giving/history';
  static const String givingReview = '/giving/review';
}
