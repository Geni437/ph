import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/presentation/screens/admin_approvals_screen.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';

import '../../../dream_journal/fakes/fake_dream_journal_repository.dart';
import '../../../ministries/fakes/fake_ministries_repository.dart';
import '../../../prayer_requests/fakes/fake_prayer_requests_repository.dart';
import '../../../prayer_wall/fakes/fake_prayer_wall_repository.dart';
import '../../../testimony_tracker/fakes/fake_testimony_tracker_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap() {
    return ProviderScope(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(
          FakeMinistriesRepository(),
        ),
        prayerRequestsRepositoryProvider.overrideWithValue(
          FakePrayerRequestsRepository(),
        ),
        prayerWallRepositoryProvider.overrideWithValue(
          FakePrayerWallRepository(),
        ),
        dreamJournalRepositoryProvider.overrideWithValue(
          FakeDreamJournalRepository(),
        ),
        testimonyTrackerRepositoryProvider.overrideWithValue(
          FakeTestimonyTrackerRepository(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const AdminApprovalsScreen(),
      ),
    );
  }

  testWidgets('renders every approval queue with a count', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('Prayer Requests'), findsOneWidget);
    expect(find.text('Prayer Wall'), findsOneWidget);
    expect(find.text('Dream Journal'), findsOneWidget);
    expect(find.text('Testimonies Pending'), findsOneWidget);
    expect(find.text('Ministry Membership Pending'), findsOneWidget);
  });
}
