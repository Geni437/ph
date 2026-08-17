// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_study_lesson_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BibleStudyLessonDeleteViewModel)
final bibleStudyLessonDeleteViewModelProvider =
    BibleStudyLessonDeleteViewModelFamily._();

final class BibleStudyLessonDeleteViewModelProvider
    extends
        $NotifierProvider<BibleStudyLessonDeleteViewModel, AsyncValue<void>> {
  BibleStudyLessonDeleteViewModelProvider._({
    required BibleStudyLessonDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bibleStudyLessonDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bibleStudyLessonDeleteViewModelHash();

  @override
  String toString() {
    return r'bibleStudyLessonDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BibleStudyLessonDeleteViewModel create() => BibleStudyLessonDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BibleStudyLessonDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bibleStudyLessonDeleteViewModelHash() =>
    r'94be8bdb02b6d1fdd82693776e5c502ca7ee88a8';

final class BibleStudyLessonDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          BibleStudyLessonDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  BibleStudyLessonDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'bibleStudyLessonDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BibleStudyLessonDeleteViewModelProvider call(String lessonId) =>
      BibleStudyLessonDeleteViewModelProvider._(argument: lessonId, from: this);

  @override
  String toString() => r'bibleStudyLessonDeleteViewModelProvider';
}

abstract class _$BibleStudyLessonDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get lessonId => _$args;

  AsyncValue<void> build(String lessonId);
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
    element.handleCreate(ref, () => build(_$args));
  }
}
