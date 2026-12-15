import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/shell/desktop_nav_items.dart';

void main() {
  test('each sidebar heading appears once', () {
    final List<String> headings = [
      for (final DesktopNavItem item in desktopNavItems)
        if (item.section != null) item.section!,
    ];
    expect(headings, headings.toSet().toList());
  });
}
