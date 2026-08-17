// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_study_course_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BibleStudyCourseDeleteViewModel)
final bibleStudyCourseDeleteViewModelProvider =
    BibleStudyCourseDeleteViewModelFamily._();

final class BibleStudyCourseDeleteViewModelProvider
    extends
        $NotifierProvider<BibleStudyCourseDeleteViewModel, AsyncValue<void>> {
  BibleStudyCourseDeleteViewModelProvider._({
    required BibleStudyCourseDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bibleStudyCourseDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bibleStudyCourseDeleteViewModelHash();

  @override
  String toString() {
    return r'bibleStudyCourseDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BibleStudyCourseDeleteViewModel create() => BibleStudyCourseDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BibleStudyCourseDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bibleStudyCourseDeleteViewModelHash() =>
    r'fa536727d50699436599e33c9c84f547a50db68e';

final class BibleStudyCourseDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          BibleStudyCourseDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  BibleStudyCourseDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'bibleStudyCourseDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BibleStudyCourseDeleteViewModelProvider call(String courseId) =>
      BibleStudyCourseDeleteViewModelProvider._(argument: courseId, from: this);

  @override
  String toString() => r'bibleStudyCourseDeleteViewModelProvider';
}

abstract class _$BibleStudyCourseDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get courseId => _$args;

  AsyncValue<void> build(String courseId);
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
