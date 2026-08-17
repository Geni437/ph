// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_study_course_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BibleStudyCourseFormViewModel)
final bibleStudyCourseFormViewModelProvider =
    BibleStudyCourseFormViewModelProvider._();

final class BibleStudyCourseFormViewModelProvider
    extends $NotifierProvider<BibleStudyCourseFormViewModel, AsyncValue<void>> {
  BibleStudyCourseFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bibleStudyCourseFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bibleStudyCourseFormViewModelHash();

  @$internal
  @override
  BibleStudyCourseFormViewModel create() => BibleStudyCourseFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$bibleStudyCourseFormViewModelHash() =>
    r'10b7d68dc37812746d695fb940d80d184a31c701';

abstract class _$BibleStudyCourseFormViewModel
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
