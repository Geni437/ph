// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The admin app's own router — a separate `GoRouter` instance from the
/// member app's `appRouterProvider`, with its own auth-redirect logic.
/// An authenticated-but-non-admin session lands on [AdminRoutes.home]
/// exactly like an admin does — `AdminHomeScreen` itself is what shows
/// the access-denied view there (see its own doc comment) — but every
/// *other* admin route redirects a non-admin back to home first, so the
/// UI for every admin capability (content authoring, the generic
/// catalog editor, role changes on `/users`) is never reachable by a
/// merely-authenticated member, not just gated by RLS on the eventual
/// write.

@ProviderFor(adminRouter)
final adminRouterProvider = AdminRouterProvider._();

/// The admin app's own router — a separate `GoRouter` instance from the
/// member app's `appRouterProvider`, with its own auth-redirect logic.
/// An authenticated-but-non-admin session lands on [AdminRoutes.home]
/// exactly like an admin does — `AdminHomeScreen` itself is what shows
/// the access-denied view there (see its own doc comment) — but every
/// *other* admin route redirects a non-admin back to home first, so the
/// UI for every admin capability (content authoring, the generic
/// catalog editor, role changes on `/users`) is never reachable by a
/// merely-authenticated member, not just gated by RLS on the eventual
/// write.

final class AdminRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The admin app's own router — a separate `GoRouter` instance from the
  /// member app's `appRouterProvider`, with its own auth-redirect logic.
  /// An authenticated-but-non-admin session lands on [AdminRoutes.home]
  /// exactly like an admin does — `AdminHomeScreen` itself is what shows
  /// the access-denied view there (see its own doc comment) — but every
  /// *other* admin route redirects a non-admin back to home first, so the
  /// UI for every admin capability (content authoring, the generic
  /// catalog editor, role changes on `/users`) is never reachable by a
  /// merely-authenticated member, not just gated by RLS on the eventual
  /// write.
  AdminRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return adminRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$adminRouterHash() => r'276fdcfe697350adce97c7721e31decf469cf558';
