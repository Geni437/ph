import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/radio.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/media_server_provider.dart';
import 'package:kingdom_platform/features/radio/presentation/providers/radio_player_controller.dart';
import 'package:kingdom_platform/features/radio/presentation/screens/radio_screen.dart';

class _FakePlayer extends RadioPlayerController {
  final List<String> calls = [];

  @override
  RadioPlayerState build() => const RadioPlayerState();

  @override
  Future<void> listen(String url) async => calls.add('listen:$url');
}

String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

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

  Future<_FakePlayer> pump(WidgetTester tester, {bool shot = false}) async {
    tester.view
      ..physicalSize = const Size(412, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final DateTime started = DateTime.now().subtract(const Duration(minutes: 20));
    final player = _FakePlayer();
    final ThemeData theme = shot ? AppTheme.light.copyWith(textTheme: AppTheme.light.textTheme.apply(fontFamily: 'Segoe')) : AppTheme.light;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          radioPlayerControllerProvider.overrideWith(() => player),
          radioNowProvider.overrideWith(
            (ref) async => RadioNow(
              kind: RadioOnAirKind.scheduled,
              title: 'Morning Devotion',
              followStudio: false,
              startedAt: started,
              listenUrl: 'https://example.test/radio.m3u8',
              scheduleId: 's1',
              nextTitle: 'Way Maker',
            ),
          ),
          radioScheduleProvider.overrideWith(
            (ref) async => [
              RadioScheduleEntry(
                id: 's1',
                title: 'Morning Devotion',
                description: 'Scripture and prayer to start the day',
                isLive: false,
                startTime: _hhmm(started),
                dayOfWeek: started.weekday % 7,
                mediaItemId: 'm1',
                durationSeconds: 3600,
              ),
              RadioScheduleEntry(
                id: 's2',
                title: 'Youth Hour',
                isLive: true,
                startTime: '23:30:00',
                dayOfWeek: (started.weekday + 1) % 7,
                durationMinutes: 60,
              ),
            ],
          ),
        ],
        child: MaterialApp(theme: theme, debugShowCheckedModeBanner: false, home: const RadioScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return player;
  }

  testWidgets('shows what is on with progress, up next and the programme', (tester) async {
    final player = await pump(tester);
    expect(find.text('Morning Devotion'), findsWidgets);
    expect(find.text('Up next: Way Maker'), findsOneWidget);
    expect(find.textContaining('min left'), findsOneWidget);
    expect(find.text('ON NOW'), findsOneWidget);
    expect(find.text('Youth Hour'), findsOneWidget);
    await tester.tap(find.byTooltip('Listen'));
    expect(player.calls, ['listen:https://example.test/radio.m3u8']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('screenshot', (tester) async {
    final String? dir = Platform.environment['RADIO_SHOT'];
    if (dir == null) return;
    await tester.runAsync(_loadFonts);
    await pump(tester, shot: true);
    final RenderRepaintBoundary boundary = tester.renderObject(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final ui.Image image = await boundary.toImage();
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$dir/members_radio.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
  });
}
