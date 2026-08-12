// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_times_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(serviceTimes)
final serviceTimesProvider = ServiceTimesProvider._();

final class ServiceTimesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ServiceTime>>,
          List<ServiceTime>,
          FutureOr<List<ServiceTime>>
        >
    with
        $FutureModifier<List<ServiceTime>>,
        $FutureProvider<List<ServiceTime>> {
  ServiceTimesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serviceTimesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serviceTimesHash();

  @$internal
  @override
  $FutureProviderElement<List<ServiceTime>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ServiceTime>> create(Ref ref) {
    return serviceTimes(ref);
  }
}

String _$serviceTimesHash() => r'be215b664570d20f0a4407033a55d04ea42b8866';
