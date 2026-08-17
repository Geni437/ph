import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/widgets/announcements_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_church_hub_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(FakeChurchHubRepository repository) {
    return ProviderScope(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: AnnouncementsSection()),
      ),
    );
  }

  testWidgets('renders the announcement title and body once loaded', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeChurchHubRepository()));
    await tester.pumpAndSettle();

    expect(find.text(testAnnouncement.title), findsOneWidget);
    expect(find.text(testAnnouncement.body), findsOneWidget);
  });

  testWidgets('shows a retry affordance on failure', (tester) async {
    await tester.pumpWidget(
      wrap(
        FakeChurchHubRepository(
          failureToReturn: const Failure.network(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
  });
}
