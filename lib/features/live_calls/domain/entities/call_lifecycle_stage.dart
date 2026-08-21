/// A derived (never stored) lifecycle bucket shared by `CallRequest` and
/// `GroupCall` — both the member and admin dashboard tabs partition by
/// this, computed from each entity's own status + start/end timestamps
/// rather than a sixth stored status value that would need to stay in
/// sync with two independent timestamps.
enum CallLifecycleStage { pending, upcoming, active, completed, cancelled }

/// Shared by both `CallRequestX.isStartingSoon` and `GroupCallX.isStartingSoon`
/// — a client-derived "starting soon" banner is the v1 stand-in for real
/// push notifications (this app has none), so a member/admin who has the
/// app open sees it without any new table or backend piece.
const Duration startingSoonWindow = Duration(minutes: 30);

bool isWithinStartingSoonWindow(DateTime scheduledTime) {
  final Duration until = scheduledTime.difference(DateTime.now());
  return until > Duration.zero && until <= startingSoonWindow;
}
