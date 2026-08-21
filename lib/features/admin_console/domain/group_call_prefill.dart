/// Pre-fills the group-session creation form when an admin converts a
/// pending 1-on-1 request into a group session, passed via go_router
/// `extra` — same "no second fetch" reasoning `InCallArgs`/`LessonStepArgs`
/// use. Deliberately not a schema link between `call_requests` and
/// `group_calls` — this only seeds the form's initial text, it doesn't
/// couple the two records' lifecycles.
class GroupCallPrefill {
  const GroupCallPrefill({required this.title, this.description});

  final String title;
  final String? description;
}
