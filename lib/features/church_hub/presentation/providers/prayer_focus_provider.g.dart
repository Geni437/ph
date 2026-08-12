// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_focus_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(prayerFocus)
final prayerFocusProvider = PrayerFocusProvider._();

final class PrayerFocusProvider
    extends
        $FunctionalProvider<
          AsyncValue<PrayerFocus?>,
          PrayerFocus?,
          FutureOr<PrayerFocus?>
        >
    with $FutureModifier<PrayerFocus?>, $FutureProvider<PrayerFocus?> {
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

String _$prayerFocusHash() => r'48148281e5310d3c661b93886f52c583ced25887';
