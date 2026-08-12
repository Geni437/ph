// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_testimonies_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myTestimonies)
final myTestimoniesProvider = MyTestimoniesProvider._();

final class MyTestimoniesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Testimony>>,
          List<Testimony>,
          FutureOr<List<Testimony>>
        >
    with $FutureModifier<List<Testimony>>, $FutureProvider<List<Testimony>> {
  MyTestimoniesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTestimoniesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTestimoniesHash();

  @$internal
  @override
  $FutureProviderElement<List<Testimony>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Testimony>> create(Ref ref) {
    return myTestimonies(ref);
  }
}

String _$myTestimoniesHash() => r'43906e359e16ccefb1d84fdf344c9b5902755d01';
