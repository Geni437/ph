import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'plan_checklist_provider.g.dart';

/// Local-only "Reflect"/"Pray" checklist state for the Plans tab — per
/// design-handoff/DESIGN_SPEC.md §5.4's 4-item daily checklist. Only
/// Devotional/Scripture are backed by real per-lesson completion
/// (`lessonCompletionViewModelProvider`); Reflect/Pray have no backend
/// column to persist against yet, so they live here as in-memory state
/// for the session (resets on app restart) rather than block the rest
/// of the redesign on a schema change.
@riverpod
class PlanChecklistStep extends _$PlanChecklistStep {
  @override
  bool build(String lessonId, String step) => false;

  void toggle() => state = !state;
}
