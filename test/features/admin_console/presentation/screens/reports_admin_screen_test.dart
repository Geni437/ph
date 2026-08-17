import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_users_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/screens/reports_admin_screen.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';
import '../../../events/fakes/fake_events_repository.dart';
import '../../../giving/fakes/fake_giving_repository.dart';
import '../../../live_church/fakes/fake_live_church_repository.dart';
import '../../fakes/fake_admin_users_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap() {
    return ProviderScope(
      overrides: [
        givingRepositoryProvider.overrideWithValue(FakeGivingRepository()),
        adminUsersRepositoryProvider.overrideWithValue(
          FakeAdminUsersRepository(),
        ),
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
        eventsRepositoryProvider.overrideWithValue(FakeEventsRepository()),
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const ReportsAdminScreen()),
    );
  }

  testWidgets('renders every chart section', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('Giving — Last 6 Months'), findsOneWidget);
    expect(find.text('New Members — Last 6 Months'), findsOneWidget);
    // Below the fold in a ListView with two tall chart cards above it —
    // scroll it into view first, the same recipe established since
    // Phase 10 for widgets past the default test viewport.
    await tester.scrollUntilVisible(find.text('Content Published'), 300);
    await tester.pumpAndSettle();
    expect(find.text('Content Published'), findsOneWidget);
    expect(find.byType(BarChart), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
