import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/widgets/staggered_fade_slide_in.dart';

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('StaggeredFadeSlideIn', () {
    testWidgets('renders the child', (tester) async {
      await tester.pumpWidget(
        wrap(const StaggeredFadeSlideIn(index: 0, child: Text('Item'))),
      );
      // flutter_animate schedules a Timer even for a zero delay — drain
      // it so the test doesn't end with a pending Timer.
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Item'), findsOneWidget);
    });

    testWidgets('renders the child immediately when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const StaggeredFadeSlideIn(index: 3, child: Text('Item')),
          disableAnimations: true,
        ),
      );

      // No pump beyond the first frame — if the reduced-motion escape
      // hatch didn't apply, the staggered delay would still hide this.
      expect(find.text('Item'), findsOneWidget);
      expect(tester.widget<Text>(find.text('Item')).data, 'Item');
    });

    testWidgets('settles without throwing for a later index', (tester) async {
      await tester.pumpWidget(
        wrap(const StaggeredFadeSlideIn(index: 5, child: Text('Item'))),
      );
      // pumpAndSettle can return before a delayed Timer-based animation
      // start ever fires, since nothing is scheduling frames during the
      // delay — advance the fake clock past the stagger delay and the
      // animation's own duration explicitly instead.
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Item'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
