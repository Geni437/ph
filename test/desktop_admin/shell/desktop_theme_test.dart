import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // The admin is a mouse-and-keyboard tool: the phone app's 16pt extra-bold
  // buttons, 18pt reading text and full-width outlined buttons are too big.
  test('the admin theme uses desktop sizes', () {
    final ThemeData theme = DesktopTheme.light;
    expect(theme.textTheme.labelLarge?.fontSize, 14);
    expect(theme.textTheme.labelLarge?.fontWeight, FontWeight.w600);
    expect(theme.textTheme.bodyLarge?.fontSize, 15);

    final Set<WidgetState> none = {};
    for (final ButtonStyle? style in [
      theme.filledButtonTheme.style,
      theme.outlinedButtonTheme.style,
      theme.textButtonTheme.style,
      theme.elevatedButtonTheme.style,
    ]) {
      final Size? min = style?.minimumSize?.resolve(none);
      expect(min?.height, 40);
      expect(min!.width, lessThan(100)); // not full width
    }
    expect(theme.chipTheme.padding, const EdgeInsets.symmetric(horizontal: 6, vertical: 2));
    expect(theme.inputDecorationTheme.isDense, isTrue);
  });
}
