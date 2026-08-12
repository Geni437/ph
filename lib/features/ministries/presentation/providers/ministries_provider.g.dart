// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministries_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ministries)
final ministriesProvider = MinistriesProvider._();

final class MinistriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Ministry>>,
          List<Ministry>,
          FutureOr<List<Ministry>>
        >
    with $FutureModifier<List<Ministry>>, $FutureProvider<List<Ministry>> {
  MinistriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ministriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ministriesHash();

  @$internal
  @override
  $FutureProviderElement<List<Ministry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Ministry>> create(Ref ref) {
    return ministries(ref);
  }
}

String _$ministriesHash() => r'35a1a3f2354a170ce8df1ed14052d86ff25ae9df';
