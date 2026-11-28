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
    r'4e86ded09c119964af198ce49e6a5661cc255860';
