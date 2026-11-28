// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_note_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myStudyNotes)
final myStudyNotesProvider = MyStudyNotesProvider._();

final class MyStudyNotesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StudyNote>>,
          List<StudyNote>,
          FutureOr<List<StudyNote>>
        >
    with $FutureModifier<List<StudyNote>>, $FutureProvider<List<StudyNote>> {
  MyStudyNotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myStudyNotesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myStudyNotesHash();

  @$internal
  @override
  $FutureProviderElement<List<StudyNote>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StudyNote>> create(Ref ref) {
    return myStudyNotes(ref);
  }
}

String _$myStudyNotesHash() => r'00b274bfbaa2dd70df50f395999267fff92e3225';

@ProviderFor(notesForLesson)
final notesForLessonProvider = NotesForLessonFamily._();

final class NotesForLessonProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StudyNote>>,
          List<StudyNote>,
          FutureOr<List<StudyNote>>
        >
    with $FutureModifier<List<StudyNote>>, $FutureProvider<List<StudyNote>> {
  NotesForLessonProvider._({
    required NotesForLessonFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'notesForLessonProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$notesForLessonHash();

  @override
  String toString() {
    return r'notesForLessonProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<StudyNote>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StudyNote>> create(Ref ref) {
    final argument = this.argument as String;
    return notesForLesson(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NotesForLessonProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$notesForLessonHash() => r'156426b8e05274f06744ce51197abb9efab10a1f';

final class NotesForLessonFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<StudyNote>>, String> {
  NotesForLessonFamily._()
    : super(
        retry: null,
        name: r'notesForLessonProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NotesForLessonProvider call(String lessonId) =>
      NotesForLessonProvider._(argument: lessonId, from: this);

  @override
  String toString() => r'notesForLessonProvider';
}

@ProviderFor(notesForVerse)
final notesForVerseProvider = NotesForVerseFamily._();

final class NotesForVerseProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StudyNote>>,
          List<StudyNote>,
          FutureOr<List<StudyNote>>
        >
    with $FutureModifier<List<StudyNote>>, $FutureProvider<List<StudyNote>> {
  NotesForVerseProvider._({
    required NotesForVerseFamily super.from,
    required (String, int, int) super.argument,
  }) : super(
         retry: null,
         name: r'notesForVerseProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$notesForVerseHash();

  @override
  String toString() {
    return r'notesForVerseProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<StudyNote>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StudyNote>> create(Ref ref) {
    final argument = this.argument as (String, int, int);
    return notesForVerse(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is NotesForVerseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$notesForVerseHash() => r'9b8fe4ea6ff66143f1c5ca1b91d29d0814eba79d';

final class NotesForVerseFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<StudyNote>>,
          (String, int, int)
        > {
  NotesForVerseFamily._()
    : super(
        retry: null,
        name: r'notesForVerseProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  NotesForVerseProvider call(String book, int chapter, int verse) =>
      NotesForVerseProvider._(argument: (book, chapter, verse), from: this);

  @override
  String toString() => r'notesForVerseProvider';
}

/// Imperative create/delete, driving `StudyNoteEditorSheet`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.

@ProviderFor(StudyNoteFormViewModel)
final studyNoteFormViewModelProvider = StudyNoteFormViewModelProvider._();

/// Imperative create/delete, driving `StudyNoteEditorSheet`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.
final class StudyNoteFormViewModelProvider
    extends $NotifierProvider<StudyNoteFormViewModel, AsyncValue<void>> {
  /// Imperative create/delete, driving `StudyNoteEditorSheet`. Same
  /// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.
  StudyNoteFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studyNoteFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studyNoteFormViewModelHash();

  @$internal
  @override
  StudyNoteFormViewModel create() => StudyNoteFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$studyNoteFormViewModelHash() =>
    r'c91737b12a4d29627c8c505cb5c9e7b6cae6c3d6';

/// Imperative create/delete, driving `StudyNoteEditorSheet`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `BookmarkToggle`.

abstract class _$StudyNoteFormViewModel extends $Notifier<AsyncValue<void>> {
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
