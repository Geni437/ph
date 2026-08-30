import 'dart:io' show Platform;

import 'package:app_links/app_links.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'admin_router.dart';
import 'admin_routes.dart';

part 'admin_deep_link_handler.g.dart';

/// The admin app's own copy of `DeepLinkHandler` — admins reset passwords
/// through the same `kingdomplatform://reset-callback` link, but the
/// member app's handler navigates `appRouterProvider`, a `GoRouter`
/// instance that isn't the one mounted in this app's widget tree (that's
/// `adminRouterProvider`). Reusing the member handler as-is would call
/// `.go()` on a disconnected router and silently do nothing.
@Riverpod(keepAlive: true)
class AdminDeepLinkHandler extends _$AdminDeepLinkHandler {
  @override
  void build() {
    // Windows has no OS-level registration for the `kingdomplatform://`
    // scheme, so there's nothing for app_links to ever receive there —
    // ForgotPasswordScreen's paste-your-link fallback covers this platform
    // instead.
    if (Platform.isWindows) return;
    final appLinks = AppLinks();
    final subscription = appLinks.uriLinkStream.listen(_handleUri);
    ref.onDispose(subscription.cancel);
  }

  void _handleUri(Uri uri) {
    if (uri.scheme == 'kingdomplatform' && uri.host == 'reset-callback') {
      ref.read(adminRouterProvider).go(AdminRoutes.resetPassword);
    }
  }
}
