/// A derived (never stored) lifecycle bucket shared by `CallRequest` and
/// `GroupCall` — both the member and admin dashboard tabs partition by
/// this, computed from each entity's own status + start/end timestamps
/// rather than a sixth stored status value that would need to stay in
/// sync with two independent timestamps.
enum CallLifecycleStage { pending, upcoming, active, completed, cancelled }
