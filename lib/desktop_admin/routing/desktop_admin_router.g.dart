// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'desktop_admin_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Windows desktop admin app's own `GoRouter` — a different route tree
/// from [adminRouter] (desktop screens instead of mobile ones, wrapped in
/// [DesktopShellScaffold] instead of each owning its own `Scaffold`), but
/// the exact same [adminRouteRedirect] auth/role gate, since both apps
/// must enforce that identically.
///
/// Module routes are added incrementally as each is migrated to a real
/// desktop screen — until then, `desktopNavItems` entries with no route
/// registered here simply hit `errorBuilder` below.

@ProviderFor(desktopAdminRouter)
final desktopAdminRouterProvider = DesktopAdminRouterProvider._();

/// The Windows desktop admin app's own `GoRouter` — a different route tree
/// from [adminRouter] (desktop screens instead of mobile ones, wrapped in
/// [DesktopShellScaffold] instead of each owning its own `Scaffold`), but
/// the exact same [adminRouteRedirect] auth/role gate, since both apps
/// must enforce that identically.
///
/// Module routes are added incrementally as each is migrated to a real
/// desktop screen — until then, `desktopNavItems` entries with no route
/// registered here simply hit `errorBuilder` below.

final class DesktopAdminRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The Windows desktop admin app's own `GoRouter` — a different route tree
  /// from [adminRouter] (desktop screens instead of mobile ones, wrapped in
  /// [DesktopShellScaffold] instead of each owning its own `Scaffold`), but
  /// the exact same [adminRouteRedirect] auth/role gate, since both apps
  /// must enforce that identically.
  ///
  /// Module routes are added incrementally as each is migrated to a real
  /// desktop screen — until then, `desktopNavItems` entries with no route
  /// registered here simply hit `errorBuilder` below.
  DesktopAdminRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'desktopAdminRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$desktopAdminRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return desktopAdminRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$desktopAdminRouterHash() =>
    r'dc7a82cc868f8a6de62a9c2dfd086f015262f8d8';
