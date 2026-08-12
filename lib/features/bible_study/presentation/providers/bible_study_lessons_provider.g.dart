// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_study_lessons_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every lesson across every course, in one fetch — the course-lessons
/// screen and the lesson-detail screen both just filter/find within
/// this same already-fetched list, no second query.

@ProviderFor(bibleStudyLessons)
final bibleStudyLessonsProvider = BibleStudyLessonsProvider._();

/// Every lesson across every course, in one fetch — the course-lessons
/// screen and the lesson-detail screen both just filter/find within
/// this same already-fetched list, no second query.

final class BibleStudyLessonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BibleStudyLesson>>,
          List<BibleStudyLesson>,
          FutureOr<List<BibleStudyLesson>>
        >
    with
        $FutureModifier<List<BibleStudyLesson>>,
        $FutureProvider<List<BibleStudyLesson>> {
  /// Every lesson across every course, in one fetch — the course-lessons
  /// screen and the lesson-detail screen both just filter/find within
  /// this same already-fetched list, no second query.
  BibleStudyLessonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bibleStudyLessonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bibleStudyLessonsHash();

  @$internal
  @override
  $FutureProviderElement<List<BibleStudyLesson>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BibleStudyLesson>> create(Ref ref) {
    return bibleStudyLessons(ref);
  }
}

String _$bibleStudyLessonsHash() => r'efa7fb97f4b969b3a9a48b2354feba3dcafedd33';
