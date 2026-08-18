// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scripture_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(scriptureRepository)
final scriptureRepositoryProvider = ScriptureRepositoryProvider._();

final class ScriptureRepositoryProvider
    extends
        $FunctionalProvider<
          ScriptureRepository,
          ScriptureRepository,
          ScriptureRepository
        >
    with $Provider<ScriptureRepository> {
  ScriptureRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scriptureRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scriptureRepositoryHash();

  @$internal
  @override
  $ProviderElement<ScriptureRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ScriptureRepository create(Ref ref) {
    return scriptureRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScriptureRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScriptureRepository>(value),
    );
  }
}

String _$scriptureRepositoryHash() =>
    r'8ec0c149394c0524f074eac7e4b054fbdb7962ac';
