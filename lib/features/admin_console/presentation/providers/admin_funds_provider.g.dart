// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_funds_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every fund regardless of active state — unlike `GivingRepository`'s
/// `getFunds()`, which only returns active ones for the member giving
/// screen.

@ProviderFor(adminFunds)
final adminFundsProvider = AdminFundsProvider._();

/// Every fund regardless of active state — unlike `GivingRepository`'s
/// `getFunds()`, which only returns active ones for the member giving
/// screen.

final class AdminFundsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Fund>>,
          List<Fund>,
          FutureOr<List<Fund>>
        >
    with $FutureModifier<List<Fund>>, $FutureProvider<List<Fund>> {
  /// Every fund regardless of active state — unlike `GivingRepository`'s
  /// `getFunds()`, which only returns active ones for the member giving
  /// screen.
  AdminFundsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminFundsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminFundsHash();

  @$internal
  @override
  $FutureProviderElement<List<Fund>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Fund>> create(Ref ref) {
    return adminFunds(ref);
  }
}

String _$adminFundsHash() => r'59ef25a2daf416622180b4e7c106399663292f38';
