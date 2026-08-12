import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';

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

  group('PremiumTextField', () {
    testWidgets('renders label and hint', (tester) async {
      await tester.pumpWidget(
        wrap(const PremiumTextField(label: 'Email', hint: 'you@example.com')),
      );

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('you@example.com'), findsOneWidget);
    });

    testWidgets('renders errorText below the field', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PremiumTextField(
            label: 'Email',
            errorText: 'Enter a valid email address.',
          ),
        ),
      );

      expect(find.text('Enter a valid email address.'), findsOneWidget);
    });

    testWidgets('onChanged fires as the user types', (tester) async {
      String? typed;
      await tester.pumpWidget(
        wrap(
          PremiumTextField(label: 'Name', onChanged: (value) => typed = value),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Ann');

      expect(typed, 'Ann');
    });

    testWidgets('showObscureToggle flips obscureText', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PremiumTextField(
            label: 'Password',
            obscureText: true,
            showObscureToggle: true,
          ),
        ),
      );

      TextField textField() => tester.widget<TextField>(find.byType(TextField));

      expect(textField().obscureText, isTrue);

      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();

      expect(textField().obscureText, isFalse);
    });

    testWidgets('disabled field ignores input', (tester) async {
      String? typed;
      await tester.pumpWidget(
        wrap(
          PremiumTextField(
            label: 'Name',
            enabled: false,
            onChanged: (value) => typed = value,
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Ann');

      expect(typed, isNull);
    });
  });
}
