// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_note_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(studyNoteRepository)
final studyNoteRepositoryProvider = StudyNoteRepositoryProvider._();

final class StudyNoteRepositoryProvider
    extends
        $FunctionalProvider<
          StudyNoteRepository,
          StudyNoteRepository,
          StudyNoteRepository
        >
    with $Provider<StudyNoteRepository> {
  StudyNoteRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studyNoteRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studyNoteRepositoryHash();

  @$internal
  @override
  $ProviderElement<StudyNoteRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StudyNoteRepository create(Ref ref) {
    return studyNoteRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StudyNoteRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StudyNoteRepository>(value),
    );
  }
}

String _$studyNoteRepositoryHash() =>
    r'f4b98882238942e619958ff3216aaacc90240fdd';
