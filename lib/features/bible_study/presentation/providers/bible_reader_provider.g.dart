// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bible_reader_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bibleChapter)
final bibleChapterProvider = BibleChapterFamily._();

final class BibleChapterProvider
    extends
        $FunctionalProvider<
          AsyncValue<ScripturePassage>,
          ScripturePassage,
          FutureOr<ScripturePassage>
        >
    with $FutureModifier<ScripturePassage>, $FutureProvider<ScripturePassage> {
  BibleChapterProvider._({
    required BibleChapterFamily super.from,
    required (String, int) super.argument,
  }) : super(
         retry: null,
         name: r'bibleChapterProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bibleChapterHash();

  @override
  String toString() {
    return r'bibleChapterProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ScripturePassage> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ScripturePassage> create(Ref ref) {
    final argument = this.argument as (String, int);
    return bibleChapter(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is BibleChapterProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bibleChapterHash() => r'a8e10524aecca2c7bb411b22415e18c2d190e0ae';

final class BibleChapterFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ScripturePassage>, (String, int)> {
  BibleChapterFamily._()
    : super(
        retry: null,
        name: r'bibleChapterProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BibleChapterProvider call(String book, int chapter) =>
      BibleChapterProvider._(argument: (book, chapter), from: this);

  @override
  String toString() => r'bibleChapterProvider';
}
