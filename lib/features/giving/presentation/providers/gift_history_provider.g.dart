// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(giftHistory)
final giftHistoryProvider = GiftHistoryProvider._();

final class GiftHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Gift>>,
          List<Gift>,
          FutureOr<List<Gift>>
        >
    with $FutureModifier<List<Gift>>, $FutureProvider<List<Gift>> {
  GiftHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'giftHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$giftHistoryHash();

  @$internal
  @override
  $FutureProviderElement<List<Gift>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Gift>> create(Ref ref) {
    return giftHistory(ref);
  }
}

String _$giftHistoryHash() => r'8904a99e56422954ce6b26abaccfd82ad937cbea';
