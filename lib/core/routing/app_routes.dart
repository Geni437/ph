/// Route path constants. Centralized so a path never needs to be
/// hand-typed at more than one call site.
abstract final class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String sermons = '/sermons';
  static const String mySermons = '/sermons/my';
  static const String live = '/live';
  static const String giving = '/giving';
  static const String givingHistory = '/giving/history';
  static const String givingReview = '/giving/review';
  static const String givingPaypalCheckout = '/giving/checkout';
  static const String events = '/events';
  static const String myEvents = '/events/my';
  static const String ministries = '/ministries';
  static const String myMinistries = '/ministries/my';
  static const String prayerRequests = '/prayer-requests';
  static const String myPrayerRequests = '/prayer-requests/my';
  static const String prayerRequestsReview = '/prayer-requests/review';
  static const String prayerWall = '/prayer-wall';
  static const String growthTracker = '/growth-tracker';
  static const String dreamJournal = '/dream-journal';
  static const String newDreamEntry = '/dream-journal/new';
  static const String dreamJournalReview = '/dream-journal/review';
  static const String testimonies = '/testimonies';
  static const String myTestimonies = '/testimonies/my';
  static const String newTestimony = '/testimonies/new';
  static const String testimonyReview = '/testimonies/review';
  static const String bibleStudy = '/bible-study';
  static const String propheticWord = '/prophetic-word';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String liveCalls = '/live-calls';
  static const String liveCallsNew = '/live-calls/new';
  static const String liveCallsMy = '/live-calls/my';
  static const String liveCallInProgress = '/live-calls/call';
  static String callRequestDetail(String requestId) =>
      '/live-calls/requests/$requestId';
  static String groupCallDetail(String groupCallId) =>
      '/live-calls/groups/$groupCallId';
  static const String communityFeed = '/community';
  static const String communityFeedNew = '/community/new';
  static String communityPostDetail(String postId) => '/community/$postId';

  static String givingFund(String fundId) => '/giving/$fundId';
  static String sermonDetail(String sermonId) => '/sermons/$sermonId';
  static String eventDetail(String eventId) => '/events/$eventId';
  static String ministryDetail(String ministryId) => '/ministries/$ministryId';
  static String ministryMembers(String ministryId) =>
      '/ministries/$ministryId/members';
  static String dreamEntry(String entryId) => '/dream-journal/$entryId';
  static String testimony(String testimonyId) => '/testimonies/$testimonyId';
  static String bibleStudyCourse(String courseId) => '/bible-study/$courseId';
  static String bibleStudyLesson(String courseId, String lessonId) =>
      '/bible-study/$courseId/$lessonId';
  static String bibleStudyScripture(String courseId, String lessonId) =>
      '/bible-study/$courseId/$lessonId/scripture';
}
