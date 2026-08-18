// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scripture_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(scripturePassage)
final scripturePassageProvider = ScripturePassageFamily._();

final class ScripturePassageProvider
    extends
        $FunctionalProvider<
          AsyncValue<ScripturePassage>,
          ScripturePassage,
          FutureOr<ScripturePassage>
        >
    with $FutureModifier<ScripturePassage>, $FutureProvider<ScripturePassage> {
  ScripturePassageProvider._({
    required ScripturePassageFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'scripturePassageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$scripturePassageHash();

  @override
  String toString() {
    return r'scripturePassageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ScripturePassage> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ScripturePassage> create(Ref ref) {
    final argument = this.argument as String;
    return scripturePassage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ScripturePassageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$scripturePassageHash() => r'121928877ecd1012bb8fa97f323a058b957a1560';

final class ScripturePassageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ScripturePassage>, String> {
  ScripturePassageFamily._()
    : super(
        retry: null,
        name: r'scripturePassageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ScripturePassageProvider call(String reference) =>
      ScripturePassageProvider._(argument: reference, from: this);

  @override
  String toString() => r'scripturePassageProvider';
}
