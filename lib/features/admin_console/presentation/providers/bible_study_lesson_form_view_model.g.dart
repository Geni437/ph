// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_study_lesson_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BibleStudyLessonFormViewModel)
final bibleStudyLessonFormViewModelProvider =
    BibleStudyLessonFormViewModelProvider._();

final class BibleStudyLessonFormViewModelProvider
    extends $NotifierProvider<BibleStudyLessonFormViewModel, AsyncValue<void>> {
  BibleStudyLessonFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bibleStudyLessonFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bibleStudyLessonFormViewModelHash();

  @$internal
  @override
  BibleStudyLessonFormViewModel create() => BibleStudyLessonFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$bibleStudyLessonFormViewModelHash() =>
    r'5f1aca08a182c19bd2db090300b1e3b4cf4895ea';

abstract class _$BibleStudyLessonFormViewModel
    extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
