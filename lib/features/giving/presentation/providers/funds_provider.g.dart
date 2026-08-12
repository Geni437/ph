// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'funds_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(funds)
final fundsProvider = FundsProvider._();

final class FundsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Fund>>,
          List<Fund>,
          FutureOr<List<Fund>>
        >
    with $FutureModifier<List<Fund>>, $FutureProvider<List<Fund>> {
  FundsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fundsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fundsHash();

  @$internal
  @override
  $FutureProviderElement<List<Fund>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Fund>> create(Ref ref) {
    return funds(ref);
  }
}

String _$fundsHash() => r'c2d798eb77a524c270e6ae9b4596d7e21ba71385';
