import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/download_state.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/downloads_view_model.dart';
import 'package:kingdom_platform/features/live_church/presentation/widgets/download_button.dart';

import '../../fakes/fake_live_church_repository.dart';

/// Pins `DownloadsViewModel`'s state for [testSermon] instead of exercising
/// the real repository — this widget only needs to prove it renders each
/// of the three visual states correctly.
class FixedDownloadsViewModel extends DownloadsViewModel {
  FixedDownloadsViewModel(this._fixedState);

  final DownloadState _fixedState;

  @override
  Future<DownloadState> build(String sermonId) async => _fixedState;
}

void main() {
  Widget wrap(DownloadState state) {
    return ProviderScope(
      overrides: [
        downloadsViewModelProvider(
          testSermon.id,
        ).overrideWith(() => FixedDownloadsViewModel(state)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: DownloadButton(sermon: testSermon)),
      ),
    );
  }

  testWidgets('not downloaded shows a download icon', (tester) async {
    await tester.pumpWidget(wrap(const DownloadState.notDownloaded()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.download_outlined), findsOneWidget);
  });

  testWidgets('downloading shows progress with an accessible label', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const DownloadState.downloading(0.4)));
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Downloading, 40 percent'), findsOneWidget);
  });

  testWidgets('downloaded shows a remove-download icon', (tester) async {
    await tester.pumpWidget(
      wrap(const DownloadState.downloaded('/tmp/sermon.mp3')),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.download_done), findsOneWidget);
  });

  testWidgets('renders nothing for a sermon with no audio', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: DownloadButton(sermon: testVideoOnlySermon)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DownloadButton), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });
}
