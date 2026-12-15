import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/routing/admin_routes.dart';
import 'package:kingdom_platform/desktop_admin/modules/prayer/prayer_desktop_screen.dart';
import 'package:kingdom_platform/desktop_admin/shell/desktop_nav_items.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer/data/repositories/prayer_repository_impl.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/admin_prayer_request.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/prayer_request.dart';

import '../../features/prayer/fakes/fake_prayer_repository.dart';

final GlobalKey _shotKey = GlobalKey();

List<AdminPrayerRequest> _requests() {
  final DateTime now = DateTime.now();
  return [
    AdminPrayerRequest(
      request: PrayerRequest(
        id: 'r1',
        message: 'Please pray for my mother, she goes into surgery on Thursday.',
        createdAt: now.subtract(const Duration(hours: 3)),
        isAnonymous: true,
        shareOnWall: true,
        prayedCount: 12,
      ),
      askerName: 'Jane Doe',
      askerPhone: '+264 81 555 0101',
    ),
    AdminPrayerRequest(
      request: PrayerRequest(
        id: 'r2',
        message: 'Peace in our home',
        createdAt: now.subtract(const Duration(days: 4)),
        status: PrayerStatus.answered,
        adminReply: 'We prayed with you on Sunday.',
      ),
      askerName: 'Thomas Nghipondoka',
    ),
    AdminPrayerRequest(
      request: PrayerRequest(id: 'r3', message: 'A job for my son', createdAt: now.subtract(const Duration(days: 1))),
      askerName: 'Maria Shikongo',
    ),
  ];
}

Future<FakePrayerRepository> _pump(
  WidgetTester tester, {
  Size size = const Size(1600, 1000),
  ThemeData? theme,
  bool signedOut = false,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakePrayerRepository repo = FakePrayerRepository()..all = _requests();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prayerRepositoryProvider.overrideWithValue(repo),
        if (signedOut)
          currentUserIdProvider.overrideWith((ref) => throw const Failure.unexpected(message: 'No signed-in user.'))
        else
          currentUserIdProvider.overrideWithValue('admin1'),
      ],
      child: MaterialApp(
        theme: theme ?? DesktopTheme.light,
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(key: _shotKey, child: const Scaffold(body: PrayerDesktopScreen())),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('pending requests show first, with who asked even when anonymous', (tester) async {
    await _pump(tester);
    expect(find.text('Jane Doe'), findsWidgets);
    expect(find.text('Anonymous to members'), findsWidgets);
    expect(find.text('Maria Shikongo'), findsOneWidget);
    expect(find.text('Thomas Nghipondoka'), findsNothing); // answered, not in Pending
    expect(find.text('12 prayed'), findsWidgets);
  });

  testWidgets('filters switch between pending, answered, all and the wall', (tester) async {
    await _pump(tester);
    await tester.tap(find.textContaining('Answered'));
    await tester.pumpAndSettle();
    expect(find.text('Thomas Nghipondoka'), findsWidgets);
    expect(find.text('Maria Shikongo'), findsNothing);
    await tester.tap(find.textContaining('On the wall'));
    await tester.pumpAndSettle();
    expect(find.text('Jane Doe'), findsWidgets);
    expect(find.text('Maria Shikongo'), findsNothing);
    await tester.tap(find.textContaining('All'));
    await tester.pumpAndSettle();
    expect(find.text('Maria Shikongo'), findsWidgets);
    expect(find.text('Thomas Nghipondoka'), findsWidgets);
  });

  testWidgets('a reply is saved and the request marked answered', (tester) async {
    final FakePrayerRepository repo = await _pump(tester);
    await tester.tap(find.text('Maria Shikongo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'We prayed with you');
    await tester.tap(find.text('Save reply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark answered'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['reply:r3:We prayed with you', 'status:r3:answered']);
  });

  testWidgets('saving a reply after the session ends shows an error instead of crashing', (tester) async {
    final FakePrayerRepository repo = await _pump(tester, signedOut: true);
    await tester.tap(find.text('Maria Shikongo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'We prayed with you');
    await tester.tap(find.text('Save reply'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(repo.calls, isEmpty);
    expect(find.textContaining('No signed-in user'), findsOneWidget);
  });

  testWidgets('a wall post can be hidden', (tester) async {
    final FakePrayerRepository repo = await _pump(tester);
    await tester.tap(find.text('Jane Doe').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide from the wall'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['hidden:r1:true']);
  });

  testWidgets('an answered request can be moved back to pending', (tester) async {
    final FakePrayerRepository repo = await _pump(tester);
    await tester.tap(find.textContaining('Answered'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thomas Nghipondoka').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move back to pending'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['status:r2:pending']);
  });

  test('the sidebar lists Prayer under Community', () {
    final int i = desktopNavItems.indexWhere((n) => n.label == 'Prayer');
    expect(i, isNonNegative);
    expect(desktopNavItems[i].section, 'Community');
    expect(desktopNavItems[i].route, AdminRoutes.prayer);
  });

  testWidgets('screenshot', (tester) async {
    final String dir = '${Directory.systemTemp.path}/prayer_shots';
    Directory(dir).createSync(recursive: true);
    await tester.runAsync(_loadFonts);
    final ThemeData theme = DesktopTheme.light.copyWith(textTheme: DesktopTheme.light.textTheme.apply(fontFamily: 'Segoe'));
    for (final Size size in const [Size(1600, 1000), Size(1280, 720)]) {
      await _pump(tester, size: size, theme: theme);
      await tester.tap(find.text('Jane Doe').first);
      await tester.pumpAndSettle();
      final RenderRepaintBoundary boundary = tester.renderObject(find.byKey(_shotKey));
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/admin_prayer_${size.width.toInt()}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
    }
  });
}

Future<void> _loadFonts() async {
  final String flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  final File icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  }
  for (final String face in const ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final File file = File('C:/Windows/Fonts/$face');
    if (file.existsSync()) {
      await (FontLoader('Segoe')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
    }
  }
}
