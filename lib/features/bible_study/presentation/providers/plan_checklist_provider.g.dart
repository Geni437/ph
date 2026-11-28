// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_checklist_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Local-only "Reflect"/"Pray" checklist state for the Plans tab — per
/// design-handoff/DESIGN_SPEC.md §5.4's 4-item daily checklist. Only
/// Devotional/Scripture are backed by real per-lesson completion
/// (`lessonCompletionViewModelProvider`); Reflect/Pray have no backend
/// column to persist against yet, so they live here as in-memory state
/// for the session (resets on app restart) rather than block the rest
/// of the redesign on a schema change.

@ProviderFor(PlanChecklistStep)
final planChecklistStepProvider = PlanChecklistStepFamily._();

/// Local-only "Reflect"/"Pray" checklist state for the Plans tab — per
/// design-handoff/DESIGN_SPEC.md §5.4's 4-item daily checklist. Only
/// Devotional/Scripture are backed by real per-lesson completion
/// (`lessonCompletionViewModelProvider`); Reflect/Pray have no backend
/// column to persist against yet, so they live here as in-memory state
/// for the session (resets on app restart) rather than block the rest
/// of the redesign on a schema change.
final class PlanChecklistStepProvider
    extends $NotifierProvider<PlanChecklistStep, bool> {
  /// Local-only "Reflect"/"Pray" checklist state for the Plans tab — per
  /// design-handoff/DESIGN_SPEC.md §5.4's 4-item daily checklist. Only
  /// Devotional/Scripture are backed by real per-lesson completion
  /// (`lessonCompletionViewModelProvider`); Reflect/Pray have no backend
  /// column to persist against yet, so they live here as in-memory state
  /// for the session (resets on app restart) rather than block the rest
  /// of the redesign on a schema change.
  PlanChecklistStepProvider._({
    required PlanChecklistStepFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'planChecklistStepProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$planChecklistStepHash();

  @override
  String toString() {
    return r'planChecklistStepProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  PlanChecklistStep create() => PlanChecklistStep();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PlanChecklistStepProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$planChecklistStepHash() => r'40414a668bd2f39a05ffa2bdefd78a4bb688c383';

/// Local-only "Reflect"/"Pray" checklist state for the Plans tab — per
/// design-handoff/DESIGN_SPEC.md §5.4's 4-item daily checklist. Only
/// Devotional/Scripture are backed by real per-lesson completion
/// (`lessonCompletionViewModelProvider`); Reflect/Pray have no backend
/// column to persist against yet, so they live here as in-memory state
/// for the session (resets on app restart) rather than block the rest
/// of the redesign on a schema change.

final class PlanChecklistStepFamily extends $Family
    with
        $ClassFamilyOverride<
          PlanChecklistStep,
          bool,
          bool,
          bool,
          (String, String)
        > {
  PlanChecklistStepFamily._()
    : super(
        retry: null,
        name: r'planChecklistStepProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Local-only "Reflect"/"Pray" checklist state for the Plans tab — per
  /// design-handoff/DESIGN_SPEC.md §5.4's 4-item daily checklist. Only
  /// Devotional/Scripture are backed by real per-lesson completion
  /// (`lessonCompletionViewModelProvider`); Reflect/Pray have no backend
  /// column to persist against yet, so they live here as in-memory state
  /// for the session (resets on app restart) rather than block the rest
  /// of the redesign on a schema change.

  PlanChecklistStepProvider call(String lessonId, String step) =>
      PlanChecklistStepProvider._(argument: (lessonId, step), from: this);

  @override
  String toString() => r'planChecklistStepProvider';
}

/// Local-only "Reflect"/"Pray" checklist state for the Plans tab — per
/// design-handoff/DESIGN_SPEC.md §5.4's 4-item daily checklist. Only
/// Devotional/Scripture are backed by real per-lesson completion
/// (`lessonCompletionViewModelProvider`); Reflect/Pray have no backend
/// column to persist against yet, so they live here as in-memory state
/// for the session (resets on app restart) rather than block the rest
/// of the redesign on a schema change.

abstract class _$PlanChecklistStep extends $Notifier<bool> {
  late final _$args = ref.$arg as (String, String);
  String get lessonId => _$args.$1;
  String get step => _$args.$2;

  bool build(String lessonId, String step);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
