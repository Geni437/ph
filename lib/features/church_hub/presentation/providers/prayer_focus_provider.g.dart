// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_focus_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

@ProviderFor(prayerFocus)
final prayerFocusProvider = PrayerFocusProvider._();

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

final class PrayerFocusProvider
    extends
        $FunctionalProvider<
          AsyncValue<PrayerFocus?>,
          PrayerFocus?,
          FutureOr<PrayerFocus?>
        >
    with $FutureModifier<PrayerFocus?>, $FutureProvider<PrayerFocus?> {
  /// Relatively static content — loads instantly from cache, then syncs
  /// with Supabase in the background (see `staleWhileRevalidate`).
  PrayerFocusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerFocusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerFocusHash();

  @$internal
  @override
  $FutureProviderElement<PrayerFocus?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PrayerFocus?> create(Ref ref) {
    return prayerFocus(ref);
  }
}

String _$prayerFocusHash() => r'528f91ec262fa31a755fbdf56523ca2a4040a2ef';
