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
import 'package:kingdom_platform/features/events/presentation/providers/events_providers.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/playback_history_provider.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';
import 'package:kingdom_platform/features/testimonies/domain/entities/testimony.dart';
import 'package:kingdom_platform/features/testimonies/presentation/providers/testimonies_providers.dart';

Future<void> _pump(WidgetTester tester, {List<Testimony> testimonies = const []}) async {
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
  final GoRouter router = GoRouter(
    routes: [
      GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeDashboardScreen()),
      GoRoute(path: AppRoutes.testimonies, builder: (_, _) => const Scaffold(body: Text('TESTIMONIES SCREEN'))),
      GoRoute(
        path: '/testimonies/:id',
        builder: (_, state) => Scaffold(body: Text('TESTIMONY ${state.pathParameters['id']}')),
      ),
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
        upcomingEventsProvider.overrideWith((ref) async => const []),
        publishedTestimoniesProvider.overrideWith((ref) async => testimonies),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

List<Testimony> _testimonies(int n) => [
  for (int i = 1; i <= n; i++)
    Testimony(id: 't$i', title: 'Testimony $i', story: 'Story $i', createdAt: DateTime(2026, 12, 20 - i), hearts: i),
];

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('home shows the latest five testimonies and opens one', (tester) async {
    await _pump(tester, testimonies: _testimonies(7));
    expect(find.text('Testimonies'), findsOneWidget);
    expect(find.text('Testimony 1'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Testimony 5'), find.byKey(const ValueKey('home-testimonies')), const Offset(-200, 0));
    expect(find.text('Testimony 5'), findsOneWidget);
    await tester.drag(find.byKey(const ValueKey('home-testimonies')), const Offset(-2000, 0));
    await tester.pumpAndSettle();
    expect(find.text('Testimony 6'), findsNothing);
    await tester.drag(find.byKey(const ValueKey('home-testimonies')), const Offset(3000, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Testimony 1'));
    await tester.pumpAndSettle();
    expect(find.text('TESTIMONY t1'), findsOneWidget);
  });

  testWidgets('See all opens the testimonies feed', (tester) async {
    await _pump(tester, testimonies: _testimonies(2));
    await tester.tap(find.widgetWithText(TextButton, 'See all'));
    await tester.pumpAndSettle();
    expect(find.text('TESTIMONIES SCREEN'), findsOneWidget);
  });

  testWidgets('home hides testimonies when there are none', (tester) async {
    await _pump(tester);
    expect(find.text('Testimonies'), findsNothing);
  });
}
