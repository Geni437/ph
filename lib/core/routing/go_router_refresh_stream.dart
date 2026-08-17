import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapts a `Stream<T>` into a `ChangeNotifier` so it can be passed as
/// `GoRouter(refreshListenable:)`, while also tracking the latest emitted
/// [value] so `redirect` can read it synchronously.
///
/// `redirect` must read [value] from *this* instance rather than from a
/// separately-subscribed provider watching the same stream — two
/// independent subscriptions to one broadcast stream race each other, and
/// `redirect` could run before the other subscription had updated its own
/// cached state. Tracking the value here, updated in the same callback
/// that calls [notifyListeners], removes that race entirely.
class GoRouterRefreshStream<T> extends ChangeNotifier {
  GoRouterRefreshStream(Stream<T> stream, {required T initialValue})
    : _value = initialValue {
    _subscription = stream.listen((event) {
      _value = event;
      notifyListeners();
    });
  }

  T _value;

  T get value => _value;

  /// Forces `redirect` to be re-evaluated without a new stream event —
  /// used by the admin router to react to the signed-in profile's role
  /// resolving/changing, which isn't itself part of the auth-status
  /// stream this class wraps.
  void refresh() => notifyListeners();

  late final StreamSubscription<T> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
