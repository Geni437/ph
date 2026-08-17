// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_prophetic_content_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every daily verse/declaration entry regardless of date — unlike
/// `getDailyVerse`/`getDailyDeclaration`, which only return *today's*
/// entry of one kind for the member dashboard.

@ProviderFor(adminDailyContent)
final adminDailyContentProvider = AdminDailyContentProvider._();

/// Every daily verse/declaration entry regardless of date — unlike
/// `getDailyVerse`/`getDailyDeclaration`, which only return *today's*
/// entry of one kind for the member dashboard.

final class AdminDailyContentProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DailyContent>>,
          List<DailyContent>,
          FutureOr<List<DailyContent>>
        >
    with
        $FutureModifier<List<DailyContent>>,
        $FutureProvider<List<DailyContent>> {
  /// Every daily verse/declaration entry regardless of date — unlike
  /// `getDailyVerse`/`getDailyDeclaration`, which only return *today's*
  /// entry of one kind for the member dashboard.
  AdminDailyContentProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminDailyContentProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminDailyContentHash();

  @$internal
  @override
  $FutureProviderElement<List<DailyContent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DailyContent>> create(Ref ref) {
    return adminDailyContent(ref);
  }
}

String _$adminDailyContentHash() => r'ebd032d4240180a70d16a3c04a6a25e2f957799e';

/// Every weekly prayer focus regardless of week — unlike `getPrayerFocus`,
/// which only returns the current week's for the member dashboard.

@ProviderFor(adminPrayerFocus)
final adminPrayerFocusProvider = AdminPrayerFocusProvider._();

/// Every weekly prayer focus regardless of week — unlike `getPrayerFocus`,
/// which only returns the current week's for the member dashboard.

final class AdminPrayerFocusProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PrayerFocus>>,
          List<PrayerFocus>,
          FutureOr<List<PrayerFocus>>
        >
    with
        $FutureModifier<List<PrayerFocus>>,
        $FutureProvider<List<PrayerFocus>> {
  /// Every weekly prayer focus regardless of week — unlike `getPrayerFocus`,
  /// which only returns the current week's for the member dashboard.
  AdminPrayerFocusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminPrayerFocusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminPrayerFocusHash();

  @$internal
  @override
  $FutureProviderElement<List<PrayerFocus>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PrayerFocus>> create(Ref ref) {
    return adminPrayerFocus(ref);
  }
}

String _$adminPrayerFocusHash() => r'50f51f5f1477860b08ac2d85698763b0ba6cf060';
