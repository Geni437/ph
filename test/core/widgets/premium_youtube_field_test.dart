import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_youtube_field.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('PremiumYoutubeField', () {
    // Only the empty/no-preview case is exercised here — entering a
    // resolvable video ID builds a real YoutubePlayer (a WebView-backed
    // platform view), which no test in this codebase exercises today
    // (see sermon_detail_screen.dart/watch_live_screen.dart, both
    // untested for the same reason). The field's own label/hint rendering
    // and its "no preview until a value resolves" behavior are still
    // real, useful coverage on their own.
    testWidgets('renders the label and shows no preview when empty', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrap(
          PremiumYoutubeField(label: 'Video URL', controller: controller),
        ),
      );

      expect(find.text('Video URL'), findsOneWidget);
      expect(find.byType(YoutubePlayer), findsNothing);
    });
  });
}
