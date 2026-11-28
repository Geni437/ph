// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verse_highlight_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(versesForChapter)
final versesForChapterProvider = VersesForChapterFamily._();

final class VersesForChapterProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<VerseHighlight>>,
          List<VerseHighlight>,
          FutureOr<List<VerseHighlight>>
        >
    with
        $FutureModifier<List<VerseHighlight>>,
        $FutureProvider<List<VerseHighlight>> {
  VersesForChapterProvider._({
    required VersesForChapterFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'versesForChapterProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$versesForChapterHash();

  @override
  String toString() {
    return r'versesForChapterProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<VerseHighlight>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<VerseHighlight>> create(Ref ref) {
    final argument = this.argument as (String, int);
    return versesForChapter(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is VersesForChapterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$versesForChapterHash() => r'3c90bd111d629ffc3a466f3f31856da6c309f23a';

final class VersesForChapterFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<VerseHighlight>>,
          (String, int)
        > {
  VersesForChapterFamily._()
    : super(
        retry: null,
        name: r'versesForChapterProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  VersesForChapterProvider call(String book, int chapter) =>
      VersesForChapterProvider._(argument: (book, chapter), from: this);

  @override
  String toString() => r'versesForChapterProvider';
}

/// Imperative set/remove, driving `HighlightableVerseText`'s color
/// popover. Same `AsyncValue<void>`-as-in-flight-signal shape as
/// `BookmarkToggle`.

@ProviderFor(VerseHighlightToggle)
final verseHighlightToggleProvider = VerseHighlightToggleProvider._();

/// Imperative set/remove, driving `HighlightableVerseText`'s color
/// popover. Same `AsyncValue<void>`-as-in-flight-signal shape as
/// `BookmarkToggle`.
final class VerseHighlightToggleProvider
    extends $NotifierProvider<VerseHighlightToggle, AsyncValue<void>> {
  /// Imperative set/remove, driving `HighlightableVerseText`'s color
  /// popover. Same `AsyncValue<void>`-as-in-flight-signal shape as
  /// `BookmarkToggle`.
  VerseHighlightToggleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verseHighlightToggleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verseHighlightToggleHash();

  @$internal
  @override
  VerseHighlightToggle create() => VerseHighlightToggle();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$verseHighlightToggleHash() =>
    r'c907e8fda60fb5d0655e2ab0f8c38efa37dbc4b5';

/// Imperative set/remove, driving `HighlightableVerseText`'s color
/// popover. Same `AsyncValue<void>`-as-in-flight-signal shape as
/// `BookmarkToggle`.

abstract class _$VerseHighlightToggle extends $Notifier<AsyncValue<void>> {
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
