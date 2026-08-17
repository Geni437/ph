import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_image_picker_field.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('shows a placeholder when no image is set', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      wrap(
        PremiumImagePickerField(
          label: 'Thumbnail',
          controller: controller,
          storageFolder: 'sermons',
        ),
      ),
    );

    expect(find.text('Thumbnail'), findsOneWidget);
    expect(find.text('Select Image'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('shows a preview and a clear button when a URL is prefilled', (
    tester,
  ) async {
    final controller = TextEditingController(
      text: 'https://example.com/photo.jpg',
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      wrap(
        PremiumImagePickerField(
          label: 'Thumbnail',
          controller: controller,
          storageFolder: 'sermons',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Select Image'), findsNothing);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });

  testWidgets('tapping the clear button empties the controller and notifies', (
    tester,
  ) async {
    final controller = TextEditingController(
      text: 'https://example.com/photo.jpg',
    );
    addTearDown(controller.dispose);
    String? notified;

    await tester.pumpWidget(
      wrap(
        PremiumImagePickerField(
          label: 'Thumbnail',
          controller: controller,
          storageFolder: 'sermons',
          onChanged: (value) => notified = value,
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(controller.text, isEmpty);
    expect(notified, '');
    expect(find.text('Select Image'), findsOneWidget);
  });
}
