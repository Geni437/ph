// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sermons_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sermons)
final sermonsProvider = SermonsProvider._();

final class SermonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sermon>>,
          List<Sermon>,
          FutureOr<List<Sermon>>
        >
    with $FutureModifier<List<Sermon>>, $FutureProvider<List<Sermon>> {
  SermonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sermonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sermonsHash();

  @$internal
  @override
  $FutureProviderElement<List<Sermon>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Sermon>> create(Ref ref) {
    return sermons(ref);
  }
}

String _$sermonsHash() => r'482d914445f3a9266777ea7dd2bab869f6262e03';
