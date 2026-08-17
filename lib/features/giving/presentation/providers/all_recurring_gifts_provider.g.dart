// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_recurring_gifts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Admin-only in practice — RLS (`recurring_gifts_admin_select`) returns
/// every member's recurring gifts to an admin, an empty list to anyone
/// else.

@ProviderFor(allRecurringGifts)
final allRecurringGiftsProvider = AllRecurringGiftsProvider._();

/// Admin-only in practice — RLS (`recurring_gifts_admin_select`) returns
/// every member's recurring gifts to an admin, an empty list to anyone
/// else.

final class AllRecurringGiftsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminRecurringGift>>,
          List<AdminRecurringGift>,
          FutureOr<List<AdminRecurringGift>>
        >
    with
        $FutureModifier<List<AdminRecurringGift>>,
        $FutureProvider<List<AdminRecurringGift>> {
  /// Admin-only in practice — RLS (`recurring_gifts_admin_select`) returns
  /// every member's recurring gifts to an admin, an empty list to anyone
  /// else.
  AllRecurringGiftsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allRecurringGiftsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allRecurringGiftsHash();

  @$internal
  @override
  $FutureProviderElement<List<AdminRecurringGift>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminRecurringGift>> create(Ref ref) {
    return allRecurringGifts(ref);
  }
}

String _$allRecurringGiftsHash() => r'6cee8a2223321599d5ba82584c6a6c256421ad61';
