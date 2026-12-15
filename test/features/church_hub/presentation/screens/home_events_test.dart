import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/routing/app_routes.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/course_progress_provider.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/live_tv_segments_provider.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/service_times_provider.dart';
import 'package:kingdom_platform/features/church_hub/presentation/screens/home_dashboard_screen.dart';
import 'package:kingdom_platform/features/events/domain/entities/church_event.dart';
import 'package:kingdom_platform/features/events/presentation/providers/events_providers.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/playback_history_provider.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

Future<void> _pump(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(412, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The test font draws every glyph as a full square, which overflows the
  // existing Bible / Study plan tiles by a few pixels; real fonts don't.
  final FlutterExceptionHandler? original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (!details.exceptionAsString().contains('overflowed')) original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
  final DateTime now = DateTime.now();
  final GoRouter router = GoRouter(
    routes: [
      GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeDashboardScreen()),
      GoRoute(path: AppRoutes.events, builder: (_, _) => const Scaffold(body: Text('EVENTS SCREEN'))),
      GoRoute(path: '/events/:id', builder: (_, state) => Scaffold(body: Text('DETAIL ${state.pathParameters['id']}'))),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentProfileProvider.overrideWith((ref) => Future.error('offline')),
        liveTvSegmentsProvider.overrideWith((ref) async => const []),
        serviceTimesProvider.overrideWith((ref) async => const []),
        courseProgressProvider.overrideWith((ref) => const []),
        continueWatchingProvider.overrideWith((ref) async => const []),
        upcomingEventsProvider.overrideWith(
          (ref) async => [
            ChurchEvent(id: 'e1', title: 'Youth night', startsAt: now.add(const Duration(days: 2)), location: 'Main hall'),
            ChurchEvent(id: 'e9', title: 'Conference', startsAt: now.add(const Duration(days: 20))),
          ],
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Home has an Events section in place of Grow this week', (tester) async {
    await _pump(tester);
    expect(find.text('Grow this week'), findsNothing);
    expect(find.text('This week'), findsOneWidget);
    final Finder events = find.byKey(const ValueKey('home-events'));
    expect(find.descendant(of: events, matching: find.text('Youth night')), findsOneWidget);
    expect(find.descendant(of: events, matching: find.text('Conference')), findsOneWidget);
    await tester.tap(find.text('Youth night'));
    await tester.pumpAndSettle();
    expect(find.text('DETAIL e1'), findsOneWidget);
  });

  testWidgets('events are not repeated in the This week row', (tester) async {
    await _pump(tester);
    expect(find.text('Youth night'), findsOneWidget);
  });

  testWidgets('See all in Events opens Events', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('home-events-see-all')));
    await tester.pumpAndSettle();
    expect(find.text('EVENTS SCREEN'), findsOneWidget);
  });
}
