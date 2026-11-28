import 'package:flutter/material.dart';

/// A fixed, small palette — deliberately not a free color picker, so
/// highlights stay visually consistent and the swatch popover fits in a
/// quick long-press interaction.
enum HighlightColor {
  yellow,
  green,
  blue,
  pink;

  static HighlightColor fromRaw(String raw) => switch (raw) {
    'yellow' => HighlightColor.yellow,
    'green' => HighlightColor.green,
    'blue' => HighlightColor.blue,
    'pink' => HighlightColor.pink,
    _ => HighlightColor.yellow,
  };

  String get raw => switch (this) {
    HighlightColor.yellow => 'yellow',
    HighlightColor.green => 'green',
    HighlightColor.blue => 'blue',
    HighlightColor.pink => 'pink',
  };

  Color get swatch => switch (this) {
    HighlightColor.yellow => const Color(0xFFFFE082),
    HighlightColor.green => const Color(0xFFA5D6A7),
    HighlightColor.blue => const Color(0xFF90CAF9),
    HighlightColor.pink => const Color(0xFFF48FB1),
  };
}
