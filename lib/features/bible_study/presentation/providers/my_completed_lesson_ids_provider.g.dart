// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_completed_lesson_ids_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myCompletedLessonIds)
final myCompletedLessonIdsProvider = MyCompletedLessonIdsProvider._();

final class MyCompletedLessonIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  MyCompletedLessonIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myCompletedLessonIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myCompletedLessonIdsHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return myCompletedLessonIds(ref);
  }
}

String _$myCompletedLessonIdsHash() =>
    r'c20102c4a8dbf139ebaa22dd90e0feddf8fff9c8';
