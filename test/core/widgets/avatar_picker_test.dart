import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/avatar_picker.dart';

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

  testWidgets('shows a generic person icon with no photo or fallback initial', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(AvatarPicker(onPicked: (_) {})));

    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera), findsOneWidget);
  });

  testWidgets('shows the fallback initial instead of the person icon when given one', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(AvatarPicker(onPicked: (_) {}, fallbackInitial: 'm')),
    );

    expect(find.text('M'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsNothing);
  });

  testWidgets('shows a busy overlay and disables the camera button', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(AvatarPicker(onPicked: (_) {}, isBusy: true)));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final InkWell inkWell = tester.widget(find.byType(InkWell));
    expect(inkWell.onTap, isNull);
  });
}
