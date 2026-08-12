// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_gifts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(recurringGifts)
final recurringGiftsProvider = RecurringGiftsProvider._();

final class RecurringGiftsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecurringGift>>,
          List<RecurringGift>,
          FutureOr<List<RecurringGift>>
        >
    with
        $FutureModifier<List<RecurringGift>>,
        $FutureProvider<List<RecurringGift>> {
  RecurringGiftsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recurringGiftsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurringGiftsHash();

  @$internal
  @override
  $FutureProviderElement<List<RecurringGift>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RecurringGift>> create(Ref ref) {
    return recurringGifts(ref);
  }
}

String _$recurringGiftsHash() => r'96c57f17a64075d19c431458d6707e0a4aa034a5';
