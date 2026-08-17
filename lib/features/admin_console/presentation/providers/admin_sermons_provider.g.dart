// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_sermons_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every sermon/podcast, newest-published first — `LiveChurchRepository`'s
/// `getSermons()` already fetches every row with no filtering (confirmed
/// in its datasource), so the admin list reuses it directly rather than
/// needing a separate "all sermons" method.

@ProviderFor(adminSermons)
final adminSermonsProvider = AdminSermonsProvider._();

/// Every sermon/podcast, newest-published first — `LiveChurchRepository`'s
/// `getSermons()` already fetches every row with no filtering (confirmed
/// in its datasource), so the admin list reuses it directly rather than
/// needing a separate "all sermons" method.

final class AdminSermonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sermon>>,
          List<Sermon>,
          FutureOr<List<Sermon>>
        >
    with $FutureModifier<List<Sermon>>, $FutureProvider<List<Sermon>> {
  /// Every sermon/podcast, newest-published first — `LiveChurchRepository`'s
  /// `getSermons()` already fetches every row with no filtering (confirmed
  /// in its datasource), so the admin list reuses it directly rather than
  /// needing a separate "all sermons" method.
  AdminSermonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSermonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSermonsHash();

  @$internal
  @override
  $FutureProviderElement<List<Sermon>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Sermon>> create(Ref ref) {
    return adminSermons(ref);
  }
}

String _$adminSermonsHash() => r'fd717a6e29457b146687208730970ac0d48ae081';

@ProviderFor(adminSermonCategories)
final adminSermonCategoriesProvider = AdminSermonCategoriesProvider._();

final class AdminSermonCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Category>>,
          List<Category>,
          FutureOr<List<Category>>
        >
    with $FutureModifier<List<Category>>, $FutureProvider<List<Category>> {
  AdminSermonCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSermonCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSermonCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<Category>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Category>> create(Ref ref) {
    return adminSermonCategories(ref);
  }
}

String _$adminSermonCategoriesHash() =>
    r'42298f912e05b24e3be0e453966b7c110a3ce4b9';
