// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_declaration_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

@ProviderFor(dailyDeclaration)
final dailyDeclarationProvider = DailyDeclarationProvider._();

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).

final class DailyDeclarationProvider
    extends
        $FunctionalProvider<
          AsyncValue<DailyContent?>,
          DailyContent?,
          FutureOr<DailyContent?>
        >
    with $FutureModifier<DailyContent?>, $FutureProvider<DailyContent?> {
  /// Relatively static content — loads instantly from cache, then syncs
  /// with Supabase in the background (see `staleWhileRevalidate`).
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

String _$dailyDeclarationHash() => r'f34cbaac816b51c3d3e075ce0b17b8bad886a6b9';
