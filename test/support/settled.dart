import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/misc.dart';

/// Pumps a trivial widget tree so [container]'s providers actually settle,
/// then returns [provider]'s final `AsyncValue`. A bare `ProviderContainer`
/// with no `WidgetTester` pump behind it can hang indefinitely on the error
/// path for autodispose `FutureProvider`s — Riverpod's scheduler needs a
/// real (or fake, via `testWidgets`) Flutter binding to flush its internal
/// timers, which a plain `test()` doesn't provide.
///
/// Disposes [container] itself before returning — don't also pass it to
/// `addTearDown`. On an errored provider, Riverpod schedules a retry Timer
/// that outlives `pumpAndSettle` (which only waits for scheduled *frames*,
/// not arbitrary timers); disposing here, while still inside the test
/// body, cancels that pending retry before flutter_test's end-of-test
/// "no pending timers" invariant check runs.
Future<AsyncValue<T>> settled<T>(
  WidgetTester tester,
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
) async {
  // Starts the provider and keeps it alive for the whole pump — without an
  // active listener, nothing ever creates it, so pumpAndSettle would have
  // nothing to wait for and a later read would just see a fresh
  // AsyncLoading from creating it on the spot.
  container.listen(provider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const SizedBox()),
  );
  await tester.pumpAndSettle();
  final AsyncValue<T> result = container.read(provider);
  container.dispose();
  await tester.pump();
  return result;
}
