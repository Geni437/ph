// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_ministries_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myMinistries)
final myMinistriesProvider = MyMinistriesProvider._();

final class MyMinistriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Ministry>>,
          List<Ministry>,
          FutureOr<List<Ministry>>
        >
    with $FutureModifier<List<Ministry>>, $FutureProvider<List<Ministry>> {
  MyMinistriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myMinistriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myMinistriesHash();

  @$internal
  @override
  $FutureProviderElement<List<Ministry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Ministry>> create(Ref ref) {
    return myMinistries(ref);
  }
}

String _$myMinistriesHash() => r'fe56d27c3fe7e74e2a33f8d5e7995e4819b3da2a';
