// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_declaration_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dailyDeclaration)
final dailyDeclarationProvider = DailyDeclarationProvider._();

final class DailyDeclarationProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyContent?>,
          DailyContent?,
          FutureOr<DailyContent?>
        >
    with $FutureModifier<DailyContent?>, $FutureProvider<DailyContent?> {
  DailyDeclarationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyDeclarationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyDeclarationHash();

  @$internal
  @override
  $FutureProviderElement<DailyContent?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DailyContent?> create(Ref ref) {
    return dailyDeclaration(ref);
  }
}

String _$dailyDeclarationHash() => r'68c980b5088a3c2c1c0ac64719c23e6b2dd0bf6e';
