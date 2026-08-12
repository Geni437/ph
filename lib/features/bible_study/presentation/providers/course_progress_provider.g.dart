// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course_progress_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Pure derived provider — combines the three already-fetched lists
/// into one per-course view, the same "derive from already-fetched
/// lists" shape `habitProgressProvider` uses rather than a bespoke
/// joined query.

@ProviderFor(courseProgress)
final courseProgressProvider = CourseProgressProvider._();

/// Pure derived provider — combines the three already-fetched lists
/// into one per-course view, the same "derive from already-fetched
/// lists" shape `habitProgressProvider` uses rather than a bespoke
/// joined query.

final class CourseProgressProvider
    extends
        $FunctionalProvider<
          List<CourseProgress>,
          List<CourseProgress>,
          List<CourseProgress>
        >
    with $Provider<List<CourseProgress>> {
  /// Pure derived provider — combines the three already-fetched lists
  /// into one per-course view, the same "derive from already-fetched
  /// lists" shape `habitProgressProvider` uses rather than a bespoke
  /// joined query.
  CourseProgressProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'courseProgressProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$courseProgressHash();

  @$internal
  @override
  $ProviderElement<List<CourseProgress>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<CourseProgress> create(Ref ref) {
    return courseProgress(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<CourseProgress> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<CourseProgress>>(value),
    );
  }
}

String _$courseProgressHash() => r'4fb3c9bedf25c11576826b142887121c7678432e';
