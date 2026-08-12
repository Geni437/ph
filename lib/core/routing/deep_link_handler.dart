import 'package:app_links/app_links.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app_router.dart';
import 'app_routes.dart';

part 'deep_link_handler.g.dart';

/// Catches `kingdomplatform://reset-callback` and navigates to
/// `ResetPasswordScreen`. Supabase's SDK has already exchanged the
/// recovery token embedded in the link for a temporary session by the
/// time this fires (it listens independently via `onAuthStateChange`) —
/// this handler's only job is navigation, not session exchange.
///
/// Kept alive and started once via `ref.watch(deepLinkHandlerProvider)` in
/// `app.dart` — watched-but-unused is the correct Riverpod idiom for
/// "start this and keep it running."
@Riverpod(keepAlive: true)
class DeepLinkHandler extends _$DeepLinkHandler {
  @override
  void build() {
    final appLinks = AppLinks();
    final subscription = appLinks.uriLinkStream.listen(_handleUri);
    ref.onDispose(subscription.cancel);
  }

  void _handleUri(Uri uri) {
    if (uri.scheme == 'kingdomplatform' && uri.host == 'reset-callback') {
      ref.read(appRouterProvider).go(AppRoutes.resetPassword);
    }
  }
}
