// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dream_tags_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dreamTags)
final dreamTagsProvider = DreamTagsProvider._();

final class DreamTagsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DreamTag>>,
          List<DreamTag>,
          FutureOr<List<DreamTag>>
        >
    with $FutureModifier<List<DreamTag>>, $FutureProvider<List<DreamTag>> {
  DreamTagsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dreamTagsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dreamTagsHash();

  @$internal
  @override
  $FutureProviderElement<List<DreamTag>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DreamTag>> create(Ref ref) {
    return dreamTags(ref);
  }
}

String _$dreamTagsHash() => r'1bd171caad66e5937cb993b95103d693def2c636';
