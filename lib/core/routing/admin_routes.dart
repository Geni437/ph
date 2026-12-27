/// Route path constants for the admin app (`lib/main_admin.dart`) — kept
/// separate from `AppRoutes` since the two apps have entirely different
/// route trees, even though some destinations resolve to screens reused
/// directly from the member app's own feature folders.
///
/// Trimmed to the admin surfaces for what's left after the Prophet
/// Lincoln Ministries redesign removed every feature outside
/// design-handoff's scope: sermons/messages, live TV, Bible Study,
/// giving, users, reports, settings and the generic taxonomy editor.
abstract final class AdminRoutes {
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String home = '/';

  // Content authoring.
  static const String sermons = '/sermons';
  static const String sermonNew = '/sermons/new';
  static String sermonEdit(String sermonId) => '/sermons/$sermonId';

  static const String liveStream = '/live-stream';

  /// Desktop admin only: the live-production producer screen.
  static const String studio = '/studio';

  /// Desktop admin only: the 24/7 radio (on air, going live, programme).
  static const String radio = '/radio';

  /// Desktop admin only: the programme guide (TV and radio on one timeline).
  static const String guide = '/guide';
  static const String serviceTimeNew = '/live-stream/service-times/new';
  static String serviceTimeEdit(String id) =>
      '/live-stream/service-times/$id';

  static const String bibleStudy = '/bible-study';
  static const String bibleStudyCourseNew = '/bible-study/new';
  static String bibleStudyCourseEdit(String courseId) =>
      '/bible-study/$courseId';
  static String bibleStudyLessons(String courseId) =>
      '/bible-study/$courseId/lessons';
  static String bibleStudyLessonNew(String courseId) =>
      '/bible-study/$courseId/lessons/new';
  static String bibleStudyLessonEdit(String courseId, String lessonId) =>
      '/bible-study/$courseId/lessons/$lessonId';

  static const String giving = '/giving';
  static const String fundNew = '/giving/funds/new';
  static String fundEdit(String fundId) => '/giving/funds/$fundId';

  static const String propheticSeed = '/prophetic-seed';

  /// Community → Prayer requests.
  static const String prayer = '/prayer';

  /// Community → Prayer Watch (weekend watches and their hours).
  static const String prayerWatch = '/prayer-watch';

  /// Community → Events.
  static const String events = '/events';
  static const String testimonies = '/testimonies';

  static const String users = '/users';

  static const String reports = '/reports';
  static const String settings = '/settings';

  // Taxonomy — the generic table editor, kept for pure lookup lists only.
  // `taxonomy` is the desktop app's top-level landing page listing all
  // catalog tables at once; the mobile app still only reaches individual
  // tables via `catalog(tableKey)`, buried under Settings.
  static const String taxonomy = '/taxonomy';
  static String catalog(String tableKey) => '/catalog/$tableKey';
  static String catalogNew(String tableKey) => '/catalog/$tableKey/new';
  static String catalogEdit(String tableKey, String rowId) =>
      '/catalog/$tableKey/$rowId';
}
