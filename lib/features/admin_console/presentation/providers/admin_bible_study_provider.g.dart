// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_bible_study_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `BibleStudyRepository.getCourses()`/`getLessons()` already fetch every
/// row with no filtering, so the admin screens reuse them directly —
/// these providers exist as their own invalidation targets, kept
/// separate from the member-facing `bibleStudyCoursesProvider`/
/// `bibleStudyLessonsProvider`.

@ProviderFor(adminBibleStudyCourses)
final adminBibleStudyCoursesProvider = AdminBibleStudyCoursesProvider._();

/// `BibleStudyRepository.getCourses()`/`getLessons()` already fetch every
/// row with no filtering, so the admin screens reuse them directly —
/// these providers exist as their own invalidation targets, kept
/// separate from the member-facing `bibleStudyCoursesProvider`/
/// `bibleStudyLessonsProvider`.

final class AdminBibleStudyCoursesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BibleStudyCourse>>,
          List<BibleStudyCourse>,
          FutureOr<List<BibleStudyCourse>>
        >
    with
        $FutureModifier<List<BibleStudyCourse>>,
        $FutureProvider<List<BibleStudyCourse>> {
  /// `BibleStudyRepository.getCourses()`/`getLessons()` already fetch every
  /// row with no filtering, so the admin screens reuse them directly —
  /// these providers exist as their own invalidation targets, kept
  /// separate from the member-facing `bibleStudyCoursesProvider`/
  /// `bibleStudyLessonsProvider`.
  AdminBibleStudyCoursesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminBibleStudyCoursesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminBibleStudyCoursesHash();

  @$internal
  @override
  $FutureProviderElement<List<BibleStudyCourse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BibleStudyCourse>> create(Ref ref) {
    return adminBibleStudyCourses(ref);
  }
}

String _$adminBibleStudyCoursesHash() =>
    r'7575d28e47da11d725abd746b07e01df2d587422';

@ProviderFor(adminBibleStudyLessons)
final adminBibleStudyLessonsProvider = AdminBibleStudyLessonsProvider._();

final class AdminBibleStudyLessonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BibleStudyLesson>>,
          List<BibleStudyLesson>,
          FutureOr<List<BibleStudyLesson>>
        >
    with
        $FutureModifier<List<BibleStudyLesson>>,
        $FutureProvider<List<BibleStudyLesson>> {
  AdminBibleStudyLessonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminBibleStudyLessonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminBibleStudyLessonsHash();

  @$internal
  @override
  $FutureProviderElement<List<BibleStudyLesson>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BibleStudyLesson>> create(Ref ref) {
    return adminBibleStudyLessons(ref);
  }
}

String _$adminBibleStudyLessonsHash() =>
    r'5452b715aa517f3e64f6e28c4d878d599dae39e2';
