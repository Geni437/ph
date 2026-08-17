// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sermons_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

@ProviderFor(sermons)
final sermonsProvider = SermonsProvider._();

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

final class SermonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sermon>>,
          List<Sermon>,
          FutureOr<List<Sermon>>
        >
    with $FutureModifier<List<Sermon>>, $FutureProvider<List<Sermon>> {
  /// Relatively static content — loads instantly from cache, then syncs
  /// with Supabase in the background (see `staleWhileRevalidate`).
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

String _$sermonsHash() => r'f42d6b3bc1ad771ee2e9b75f6c4595be90a074cd';
