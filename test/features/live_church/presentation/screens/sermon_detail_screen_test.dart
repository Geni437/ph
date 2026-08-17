import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/sermon.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/sermon_detail_provider.dart';
import 'package:kingdom_platform/features/live_church/presentation/screens/sermon_detail_screen.dart';

final Sermon _testSermon = Sermon(
  id: 's1',
  title: 'Grace Abounds',
  publishedAt: DateTime(2026, 1, 4),
  speaker: 'Pastor John',
  categoryName: 'Sunday Service',
  description: 'A sermon on grace.',
  thumbnailUrl: 'https://example.com/thumb.jpg',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap() {
    return ProviderScope(
      overrides: [
        sermonDetailProvider(
          's1',
        ).overrideWith((ref) async => _testSermon),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const SermonDetailScreen(sermonId: 's1'),
      ),
    );
  }

  testWidgets('renders the sermon title, speaker, category, and description', (
    tester,
  ) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('Grace Abounds'), findsWidgets);
    expect(find.textContaining('Pastor John'), findsOneWidget);
    expect(find.text('Sunday Service'), findsOneWidget);
    expect(find.text('A sermon on grace.'), findsOneWidget);
  });
}
