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
import 'package:kingdom_platform/desktop_admin/modules/testimonies/testimonies_desktop_screen.dart';
import 'package:kingdom_platform/desktop_admin/shell/desktop_nav_items.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/testimonies/data/repositories/testimonies_repository_impl.dart';
import 'package:kingdom_platform/features/testimonies/domain/entities/testimony.dart';

import '../../features/testimonies/fakes/fake_testimonies_repository.dart';

final GlobalKey _shotKey = GlobalKey();

List<Testimony> _all() => [
  Testimony(
    id: 'p1',
    title: '11 years of stomach pain, healed',
    story: 'For eleven years I could not eat without pain.',
    createdAt: DateTime(2026, 12, 13),
    hearts: 12,
    thumbs: 4,
  ),
  Testimony(id: 'd1', title: 'Draft: new job', story: 'We prayed.', createdAt: DateTime(2026, 12, 14), isPublished: false),
];

Future<FakeTestimoniesRepository> _pump(WidgetTester tester, {Size size = const Size(1600, 1000), ThemeData? theme}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeTestimoniesRepository repo = FakeTestimoniesRepository()..everything = _all();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        testimoniesRepositoryProvider.overrideWithValue(repo),
        currentUserIdProvider.overrideWithValue('admin1'),
      ],
      child: MaterialApp(
        theme: theme ?? DesktopTheme.light,
        debugShowCheckedModeBanner: false,
        builder: (_, child) => RepaintBoundary(key: _shotKey, child: child),
        home: const Scaffold(body: TestimoniesDesktopScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('published, drafts and all filter the list', (tester) async {
    await _pump(tester);
    expect(find.text('11 years of stomach pain, healed'), findsOneWidget);
    expect(find.text('Draft: new job'), findsNothing);
    await tester.tap(find.textContaining('Drafts'));
    await tester.pumpAndSettle();
    expect(find.text('Draft: new job'), findsOneWidget);
    expect(find.text('11 years of stomach pain, healed'), findsNothing);
    await tester.tap(find.textContaining('All'));
    await tester.pumpAndSettle();
    expect(find.text('Draft: new job'), findsOneWidget);
    expect(find.text('11 years of stomach pain, healed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new testimony is saved from the form', (tester) async {
    final FakeTestimoniesRepository repo = await _pump(tester);
    await tester.tap(find.text('New testimony'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Healed');
    await tester.enterText(find.byType(TextField).at(1), 'God healed me.');
    await tester.ensureVisible(find.text('Published', skipOffstage: false));
    await tester.tap(find.text('Published'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save testimony', skipOffstage: false));
    await tester.tap(find.text('Save testimony'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['save:Healed:pub=true']);
    expect(find.text('Save testimony', skipOffstage: false), findsNothing);
  });

  testWidgets('a refused save keeps the form open', (tester) async {
    final FakeTestimoniesRepository repo = await _pump(tester);
    repo.saveFailure = const Failure.validation(message: 'Write the testimony first.');
    await tester.tap(find.text('New testimony'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save testimony', skipOffstage: false));
    await tester.tap(find.text('Save testimony'));
    await tester.pumpAndSettle();
    expect(find.text('Write the testimony first.', skipOffstage: false), findsWidgets);
    expect(find.text('Save testimony', skipOffstage: false), findsOneWidget);
  });

  testWidgets('the detail shows the reaction counts', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('11 years of stomach pain, healed'));
    await tester.pumpAndSettle();
    expect(find.text('12 loved · 4 encouraged'), findsOneWidget);
    expect(find.text('For eleven years I could not eat without pain.'), findsOneWidget);
  });

  testWidgets('publishing and unpublishing', (tester) async {
    final FakeTestimoniesRepository repo = await _pump(tester);
    await tester.tap(find.text('11 years of stomach pain, healed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unpublish'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Drafts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Draft: new job'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['publish:p1:false', 'publish:d1:true']);
  });

  testWidgets('deleting asks first', (tester) async {
    final FakeTestimoniesRepository repo = await _pump(tester);
    await tester.tap(find.text('11 years of stomach pain, healed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this testimony?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete:p1']);
  });

  test('the sidebar lists Testimonies after Events', () {
    final int events = desktopNavItems.indexWhere((n) => n.label == 'Events');
    final int testimonies = desktopNavItems.indexWhere((n) => n.label == 'Testimonies');
    expect(testimonies, events + 1);
    expect(desktopNavItems[testimonies].section, 'Community');
    expect(desktopNavItems[testimonies].route, AdminRoutes.testimonies);
  });

  testWidgets('screenshot', (tester) async {
    final String dir = '${Directory.systemTemp.path}/testimony_shots';
    Directory(dir).createSync(recursive: true);
    await tester.runAsync(_loadFonts);
    final ThemeData theme = DesktopTheme.light.copyWith(textTheme: DesktopTheme.light.textTheme.apply(fontFamily: 'Segoe'));
    for (final Size size in const [Size(1600, 1000), Size(1280, 720)]) {
      await _pump(tester, size: size, theme: theme);
      await tester.tap(find.text('11 years of stomach pain, healed'));
      await tester.pumpAndSettle();
      final RenderRepaintBoundary boundary = tester.renderObject(find.byKey(_shotKey));
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/admin_testimonies_${size.width.toInt()}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
    }
    // ignore: avoid_print, the screenshot folder is the point of this test
    print('screenshots: $dir');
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
