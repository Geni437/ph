// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_verse_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

@ProviderFor(dailyVerse)
final dailyVerseProvider = DailyVerseProvider._();

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

final class DailyVerseProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyContent?>,
          DailyContent?,
          FutureOr<DailyContent?>
        >
    with $FutureModifier<DailyContent?>, $FutureProvider<DailyContent?> {
  /// Relatively static content — loads instantly from cache, then syncs
  /// with Supabase in the background (see `staleWhileRevalidate`).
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

String _$dailyVerseHash() => r'd9d418dfa42f9b3bb85ab128ba43e8d88c0de360';
