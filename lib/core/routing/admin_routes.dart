/// Route path constants for the admin app (`lib/main_admin.dart`) — kept
/// separate from `AppRoutes` since the two apps have entirely different
/// route trees, even though several destinations resolve to screens
/// reused directly from the member app's own feature folders.
///
/// Every reused review/moderation screen lives under `/approvals/*` —
/// deliberately a different path than the new content-authoring routes
/// below it (e.g. `/ministries` is the NEW ministry-authoring list, while
/// `/approvals/ministries` is the reused member-facing browse screen used
/// to reach membership approvals) so the two purposes never collide.
abstract final class AdminRoutes {
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String home = '/';

  // Approvals — reused, unmodified review/moderation screens, reached
  // via a sub-list landing screen rather than each being its own
  // top-level Drawer entry.
  static const String approvals = '/approvals';
  static const String approvalsPrayerRequests = '/approvals/prayer-requests';
  static const String approvalsDreamJournal = '/approvals/dream-journal';
  static const String approvalsTestimonies = '/approvals/testimonies';
  static const String approvalsPrayerWall = '/approvals/prayer-wall';
  static const String approvalsMinistries = '/approvals/ministries';
  static String approvalsMinistryDetail(String ministryId) =>
      '/approvals/ministries/$ministryId';
  static String approvalsMinistryMembers(String ministryId) =>
      '/approvals/ministries/$ministryId/members';

  // Content authoring.
  static const String sermons = '/sermons';
  static const String sermonNew = '/sermons/new';
  static String sermonEdit(String sermonId) => '/sermons/$sermonId';

  static const String events = '/events';
  static const String eventNew = '/events/new';
  static String eventEdit(String eventId) => '/events/$eventId';

  static const String announcements = '/announcements';
  static const String announcementNew = '/announcements/new';
  static String announcementEdit(String announcementId) =>
      '/announcements/$announcementId';

  static const String prophetic = '/prophetic';
  static const String dailyContentNew = '/prophetic/daily/new';
  static String dailyContentEdit(String id) => '/prophetic/daily/$id';
  static const String prayerFocusNew = '/prophetic/focus/new';
  static String prayerFocusEdit(String id) => '/prophetic/focus/$id';

  static const String liveStream = '/live-stream';
  static const String serviceTimeNew = '/live-stream/service-times/new';
  static String serviceTimeEdit(String id) =>
      '/live-stream/service-times/$id';
  static const String liveTvProgramNew = '/live-stream/programs/new';
  static String liveTvProgramEdit(String id) => '/live-stream/programs/$id';

  static const String ministries = '/ministries';
  static const String ministryNew = '/ministries/new';
  static String ministryEdit(String ministryId) => '/ministries/$ministryId';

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

  static const String users = '/users';

  static const String notifications = '/notifications';
  static const String notificationNew = '/notifications/new';
  static String notificationEdit(String id) => '/notifications/$id';

  static const String reports = '/reports';
  static const String settings = '/settings';

  static const String videoCalls = '/video-calls';
  static const String videoCallInProgress = '/video-calls/call';
  static const String videoCallGroupNew = '/video-calls/groups/new';
  static String videoCallGroupEdit(String groupCallId) =>
      '/video-calls/groups/$groupCallId/edit';
  static String videoCallGroupDetail(String groupCallId) =>
      '/video-calls/groups/$groupCallId';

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
