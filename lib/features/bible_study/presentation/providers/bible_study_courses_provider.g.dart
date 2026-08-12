// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_study_courses_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bibleStudyCourses)
final bibleStudyCoursesProvider = BibleStudyCoursesProvider._();

final class BibleStudyCoursesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BibleStudyCourse>>,
          List<BibleStudyCourse>,
          FutureOr<List<BibleStudyCourse>>
        >
    with
        $FutureModifier<List<BibleStudyCourse>>,
        $FutureProvider<List<BibleStudyCourse>> {
  BibleStudyCoursesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bibleStudyCoursesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bibleStudyCoursesHash();

  @$internal
  @override
  $FutureProviderElement<List<BibleStudyCourse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BibleStudyCourse>> create(Ref ref) {
    return bibleStudyCourses(ref);
  }
}

String _$bibleStudyCoursesHash() => r'2a89957ae34c15c183c0b9cde67a9bc2f67b3d53';
