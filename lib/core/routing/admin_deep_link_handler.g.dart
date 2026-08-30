// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_deep_link_handler.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The admin app's own copy of `DeepLinkHandler` — admins reset passwords
/// through the same `kingdomplatform://reset-callback` link, but the
/// member app's handler navigates `appRouterProvider`, a `GoRouter`
/// instance that isn't the one mounted in this app's widget tree (that's
/// `adminRouterProvider`). Reusing the member handler as-is would call
/// `.go()` on a disconnected router and silently do nothing.

@ProviderFor(AdminDeepLinkHandler)
final adminDeepLinkHandlerProvider = AdminDeepLinkHandlerProvider._();

/// The admin app's own copy of `DeepLinkHandler` — admins reset passwords
/// through the same `kingdomplatform://reset-callback` link, but the
/// member app's handler navigates `appRouterProvider`, a `GoRouter`
/// instance that isn't the one mounted in this app's widget tree (that's
/// `adminRouterProvider`). Reusing the member handler as-is would call
/// `.go()` on a disconnected router and silently do nothing.
final class AdminDeepLinkHandlerProvider
    extends $NotifierProvider<AdminDeepLinkHandler, void> {
  /// The admin app's own copy of `DeepLinkHandler` — admins reset passwords
  /// through the same `kingdomplatform://reset-callback` link, but the
  /// member app's handler navigates `appRouterProvider`, a `GoRouter`
  /// instance that isn't the one mounted in this app's widget tree (that's
  /// `adminRouterProvider`). Reusing the member handler as-is would call
  /// `.go()` on a disconnected router and silently do nothing.
  AdminDeepLinkHandlerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminDeepLinkHandlerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminDeepLinkHandlerHash();

  @$internal
  @override
  AdminDeepLinkHandler create() => AdminDeepLinkHandler();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$adminDeepLinkHandlerHash() =>
    r'44bb2e6fc73faa8ee195931dacb2dce438a640df';

/// The admin app's own copy of `DeepLinkHandler` — admins reset passwords
/// through the same `kingdomplatform://reset-callback` link, but the
/// member app's handler navigates `appRouterProvider`, a `GoRouter`
/// instance that isn't the one mounted in this app's widget tree (that's
/// `adminRouterProvider`). Reusing the member handler as-is would call
/// `.go()` on a disconnected router and silently do nothing.

abstract class _$AdminDeepLinkHandler extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
