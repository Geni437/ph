import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/live_stream_control_card.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/live_stream_status.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeChurchHubRepository repository,
    required LiveStreamStatus status,
  }) {
    return ProviderScope(
      overrides: [churchHubRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: LiveStreamControlCard(status: status),
          ),
        ),
      ),
    );
  }

  testWidgets('renders the current status', (tester) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeChurchHubRepository(),
        status: const LiveStreamStatus(isLive: true, title: 'Sunday Service'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Live Stream'), findsOneWidget);
    final switchTile = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(switchTile.value, isTrue);
  });

  testWidgets('toggling live and saving forwards is_live to the repository', (
    tester,
  ) async {
    final repository = FakeChurchHubRepository();
    await tester.pumpWidget(
      wrap(
        repository: repository,
        status: const LiveStreamStatus(isLive: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.lastLiveStreamStatusUpdate?['is_live'], isTrue);
  });
}
