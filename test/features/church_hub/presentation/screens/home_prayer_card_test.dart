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
import 'package:kingdom_platform/features/live_church/presentation/providers/playback_history_provider.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('home shows the Prayer card and opens Prayer', (tester) async {
    tester.view
      ..physicalSize = const Size(412, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The test font draws every glyph as a full square, which overflows the
    // existing Bible / Study plan tiles by a few pixels; real fonts don't
    // (see home_art_test's screenshot). Only layout overflow is ignored.
    final FlutterExceptionHandler? original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!details.exceptionAsString().contains('overflowed')) original?.call(details);
    };
    addTearDown(() => FlutterError.onError = original);
    final GoRouter router = GoRouter(
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeDashboardScreen()),
        GoRoute(path: AppRoutes.prayer, builder: (_, _) => const Scaffold(body: Text('PRAYER SCREEN'))),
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
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Pray with the church'), findsOneWidget);
    await tester.tap(find.text('Prayer'));
    await tester.pumpAndSettle();
    expect(find.text('PRAYER SCREEN'), findsOneWidget);
  });
}
