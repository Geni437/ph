import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_provider.g.dart';

/// Streams `true` while the device has *some* network transport reachable
/// (wifi/mobile/etc.), `false` when none. This is graceful-degradation
/// connectivity detection only — no local cache, no write queue.
@riverpod
Stream<bool> isOnline(Ref ref) async* {
  final connectivity = Connectivity();
  // `onConnectivityChanged` only emits on transitions, not the current
  // state, so seed the stream with a real check first.
  yield !(await connectivity.checkConnectivity()).contains(
    ConnectivityResult.none,
  );
  yield* connectivity.onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
}
