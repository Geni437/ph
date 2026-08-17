// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_gifts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Admin-only in practice — RLS (`gifts_admin_select`) returns every
/// member's gifts to an admin, an empty list to anyone else.

@ProviderFor(allGifts)
final allGiftsProvider = AllGiftsProvider._();

/// Admin-only in practice — RLS (`gifts_admin_select`) returns every
/// member's gifts to an admin, an empty list to anyone else.

final class AllGiftsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminGift>>,
          List<AdminGift>,
          FutureOr<List<AdminGift>>
        >
    with $FutureModifier<List<AdminGift>>, $FutureProvider<List<AdminGift>> {
  /// Admin-only in practice — RLS (`gifts_admin_select`) returns every
  /// member's gifts to an admin, an empty list to anyone else.
  AllGiftsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allGiftsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allGiftsHash();

  @$internal
  @override
  $FutureProviderElement<List<AdminGift>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminGift>> create(Ref ref) {
    return allGifts(ref);
  }
}

String _$allGiftsHash() => r'67b33e2049839c2d35bbcbd0c06799cba41dbc63';
