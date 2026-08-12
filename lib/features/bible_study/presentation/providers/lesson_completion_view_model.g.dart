// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lesson_completion_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A member's completion toggle for one lesson. Family-keyed by
/// `lessonId` — a list of lessons must let one tile's toggle show a
/// loading state without freezing every other tile's toggle too, the
/// same reasoning `CheckInViewModel` used.

@ProviderFor(LessonCompletionViewModel)
final lessonCompletionViewModelProvider = LessonCompletionViewModelFamily._();

/// A member's completion toggle for one lesson. Family-keyed by
/// `lessonId` — a list of lessons must let one tile's toggle show a
/// loading state without freezing every other tile's toggle too, the
/// same reasoning `CheckInViewModel` used.
final class LessonCompletionViewModelProvider
    extends $NotifierProvider<LessonCompletionViewModel, AsyncValue<void>> {
  /// A member's completion toggle for one lesson. Family-keyed by
  /// `lessonId` — a list of lessons must let one tile's toggle show a
  /// loading state without freezing every other tile's toggle too, the
  /// same reasoning `CheckInViewModel` used.
  LessonCompletionViewModelProvider._({
    required LessonCompletionViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'lessonCompletionViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lessonCompletionViewModelHash();

  @override
  String toString() {
    return r'lessonCompletionViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LessonCompletionViewModel create() => LessonCompletionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LessonCompletionViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lessonCompletionViewModelHash() =>
    r'f8bb9747c546d72dbc7b819291db3edcaea8712a';

/// A member's completion toggle for one lesson. Family-keyed by
/// `lessonId` — a list of lessons must let one tile's toggle show a
/// loading state without freezing every other tile's toggle too, the
/// same reasoning `CheckInViewModel` used.

final class LessonCompletionViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          LessonCompletionViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  LessonCompletionViewModelFamily._()
    : super(
        retry: null,
        name: r'lessonCompletionViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A member's completion toggle for one lesson. Family-keyed by
  /// `lessonId` — a list of lessons must let one tile's toggle show a
  /// loading state without freezing every other tile's toggle too, the
  /// same reasoning `CheckInViewModel` used.

  LessonCompletionViewModelProvider call(String lessonId) =>
      LessonCompletionViewModelProvider._(argument: lessonId, from: this);

  @override
  String toString() => r'lessonCompletionViewModelProvider';
}

/// A member's completion toggle for one lesson. Family-keyed by
/// `lessonId` — a list of lessons must let one tile's toggle show a
/// loading state without freezing every other tile's toggle too, the
/// same reasoning `CheckInViewModel` used.

abstract class _$LessonCompletionViewModel extends $Notifier<AsyncValue<void>> {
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
