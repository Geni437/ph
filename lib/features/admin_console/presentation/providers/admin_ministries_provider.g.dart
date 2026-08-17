// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_ministries_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `MinistriesRepository.getMinistries()` already fetches every ministry
/// with no filtering, so the admin list reuses it directly — this
/// provider exists as its own invalidation target, kept separate from
/// the member-facing `ministriesProvider`.

@ProviderFor(adminMinistries)
final adminMinistriesProvider = AdminMinistriesProvider._();

/// `MinistriesRepository.getMinistries()` already fetches every ministry
/// with no filtering, so the admin list reuses it directly — this
/// provider exists as its own invalidation target, kept separate from
/// the member-facing `ministriesProvider`.

final class AdminMinistriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Ministry>>,
          List<Ministry>,
          FutureOr<List<Ministry>>
        >
    with $FutureModifier<List<Ministry>>, $FutureProvider<List<Ministry>> {
  /// `MinistriesRepository.getMinistries()` already fetches every ministry
  /// with no filtering, so the admin list reuses it directly — this
  /// provider exists as its own invalidation target, kept separate from
  /// the member-facing `ministriesProvider`.
  AdminMinistriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminMinistriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminMinistriesHash();

  @$internal
  @override
  $FutureProviderElement<List<Ministry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Ministry>> create(Ref ref) {
    return adminMinistries(ref);
  }
}

String _$adminMinistriesHash() => r'4d4fa4f663a5adb054ef1e17421d13da5bc78cf9';

@ProviderFor(adminMinistryCategories)
final adminMinistryCategoriesProvider = AdminMinistryCategoriesProvider._();

final class AdminMinistryCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MinistryCategory>>,
          List<MinistryCategory>,
          FutureOr<List<MinistryCategory>>
        >
    with
        $FutureModifier<List<MinistryCategory>>,
        $FutureProvider<List<MinistryCategory>> {
  AdminMinistryCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminMinistryCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminMinistryCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<MinistryCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MinistryCategory>> create(Ref ref) {
    return adminMinistryCategories(ref);
  }
}

String _$adminMinistryCategoriesHash() =>
    r'63f28f04aad943707d9293a754e6acb7687454ef';
