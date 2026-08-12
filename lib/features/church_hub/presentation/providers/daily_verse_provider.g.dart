// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_verse_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dailyVerse)
final dailyVerseProvider = DailyVerseProvider._();

final class DailyVerseProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyContent?>,
          DailyContent?,
          FutureOr<DailyContent?>
        >
    with $FutureModifier<DailyContent?>, $FutureProvider<DailyContent?> {
  DailyVerseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyVerseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyVerseHash();

  @$internal
  @override
  $FutureProviderElement<DailyContent?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DailyContent?> create(Ref ref) {
    return dailyVerse(ref);
  }
}

String _$dailyVerseHash() => r'90bccfdb23fb8306998ae21848d38af80d50df96';
