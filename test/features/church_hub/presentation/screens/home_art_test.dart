import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/brand_art.dart';
import 'package:kingdom_platform/core/widgets/premium_bottom_nav_bar.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/course_progress_provider.dart';
import 'package:kingdom_platform/features/church_hub/domain/entities/service_time.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/live_tv_segments_provider.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/service_times_provider.dart';
import 'package:kingdom_platform/features/events/domain/entities/church_event.dart';
import 'package:kingdom_platform/features/testimonies/domain/entities/testimony.dart';
import 'package:kingdom_platform/features/testimonies/presentation/providers/testimonies_providers.dart';
import 'package:kingdom_platform/features/events/presentation/providers/events_providers.dart';
import 'package:kingdom_platform/features/church_hub/presentation/screens/home_dashboard_screen.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/radio.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/media_server_provider.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/playback_history_provider.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

Future<void> _loadFonts() async {
  final String flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
  final File icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  }
  final Directory pub = Directory('${Platform.environment['LOCALAPPDATA']}/Pub/Cache/hosted/pub.dev');
  final File? lucide = pub.existsSync()
      ? pub
            .listSync()
            .whereType<Directory>()
            .where((d) => d.path.contains('lucide_icons_flutter'))
            .map((d) => File('${d.path}/assets/lucide.ttf'))
            .where((f) => f.existsSync())
            .firstOrNull
      : null;
  if (lucide != null) {
    await (FontLoader('packages/lucide_icons_flutter/Lucide')
          ..addFont(Future.value(ByteData.sublistView(lucide.readAsBytesSync()))))
        .load();
  }
  for (final String face in const ['segoeui.ttf', 'segoeuib.ttf']) {
    final File file = File('C:/Windows/Fonts/$face');
    if (file.existsSync()) {
      await (FontLoader('Segoe')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
    }
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('every brand icon and card background is a bundled asset', () {
    for (final BrandIcon icon in BrandIcon.values) {
      expect(File(icon.tile).existsSync(), isTrue, reason: icon.tile);
      expect(File(icon.glyph).existsSync(), isTrue, reason: icon.glyph);
    }
    for (final CardBackground background in CardBackground.values) {
      for (final String density in const ['', '2.0x/', '3.0x/']) {
        final String path = background.asset.replaceFirst('backgrounds/', 'backgrounds/$density');
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  // Visual check of Home with the new art, run with RADIO_SHOT=<dir>.
  testWidgets('home screenshot', (tester) async {
    final String? dir = Platform.environment['RADIO_SHOT'];
    if (dir == null) return;
    await tester.runAsync(_loadFonts);
    tester.view
      ..physicalSize = const Size(412, 1760)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ThemeData theme = AppTheme.light.copyWith(textTheme: AppTheme.light.textTheme.apply(fontFamily: 'Segoe'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentProfileProvider.overrideWith((ref) => Future.error('offline')),
          liveTvSegmentsProvider.overrideWith((ref) async => const []),
          serviceTimesProvider.overrideWith(
            (ref) async => const [
              ServiceTime(id: '1', label: 'Sunday Worship', dayOfWeek: 0, startTime: '09:00:00', location: 'Main sanctuary'),
              ServiceTime(id: '2', label: 'Midweek Bible Study', dayOfWeek: 3, startTime: '18:30:00'),
              ServiceTime(id: '3', label: 'Prophetic & Deliverance', dayOfWeek: 5, startTime: '18:00:00'),
            ],
          ),
          courseProgressProvider.overrideWith((ref) => const []),
          continueWatchingProvider.overrideWith((ref) async => const []),
          upcomingEventsProvider.overrideWith(
            (ref) async => [
              ChurchEvent(
                id: 'e1',
                title: 'Youth night',
                startsAt: DateTime.now().add(const Duration(days: 1)),
                location: 'Main hall',
              ),
            ],
          ),
          publishedTestimoniesProvider.overrideWith(
            (ref) async => [
              Testimony(id: 't1', title: '11 years of stomach pain, healed', story: 's', createdAt: DateTime(2026, 12, 13), hearts: 12, thumbs: 4),
              Testimony(id: 't2', title: 'A job after two years', story: 's', createdAt: DateTime(2026, 12, 6), hearts: 3),
            ],
          ),
          radioNowProvider.overrideWith(
            (ref) async => const RadioNow(
              kind: RadioOnAirKind.rotation,
              title: 'Way Maker',
              followStudio: false,
              listenUrl: 'https://example.test/radio.m3u8',
            ),
          ),
        ],
        child: MaterialApp(theme: theme, debugShowCheckedModeBanner: false, home: const HomeDashboardScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 800)));
    await tester.pump();
    await tester.runAsync(() async {
      for (final Element e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
      for (final Element e in find.byType(Ink).evaluate()) {
        final Decoration? d = (e.widget as Ink).decoration;
        if (d is BoxDecoration && d.image != null) await precacheImage(d.image!.image, e);
      }
      for (final Element e in find.byType(DecoratedBox).evaluate()) {
        final Decoration d = (e.widget as DecoratedBox).decoration;
        if (d is BoxDecoration && d.image != null) await precacheImage(d.image!.image, e);
      }
    });
    await tester.pump(const Duration(milliseconds: 100));
    final RenderRepaintBoundary boundary = tester.renderObject(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final ui.Image image = await boundary.toImage();
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/home_art.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    // The tab bar, Home selected.
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: const SizedBox(),
          bottomNavigationBar: PremiumBottomNavBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const [
              PremiumNavItem(icon: Icons.home, activeIcon: Icons.home, label: 'Home', brand: BrandIcon.church),
              PremiumNavItem(icon: Icons.tv, activeIcon: Icons.tv, label: 'Messages', brand: BrandIcon.messages),
              PremiumNavItem(icon: Icons.book, activeIcon: Icons.book, label: 'Bible', brand: BrandIcon.bible),
              PremiumNavItem(icon: Icons.event, activeIcon: Icons.event, label: 'Plans', brand: BrandIcon.studyPlan),
              PremiumNavItem(icon: Icons.favorite, activeIcon: Icons.favorite, label: 'Give', brand: BrandIcon.giving),
            ],
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (final Element e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pump(const Duration(milliseconds: 300));
    final RenderRepaintBoundary bar = tester.renderObject(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final ui.Image image = await bar.toImage();
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/tabbar.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
  });
}
