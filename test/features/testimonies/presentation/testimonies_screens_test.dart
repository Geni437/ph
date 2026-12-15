import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/routing/app_routes.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/live_service_providers.dart';
import 'package:kingdom_platform/features/testimonies/data/repositories/testimonies_repository_impl.dart';
import 'package:kingdom_platform/features/testimonies/domain/entities/testimony.dart';
import 'package:kingdom_platform/features/testimonies/presentation/screens/testimonies_screen.dart';
import 'package:kingdom_platform/features/testimonies/presentation/screens/testimony_detail_screen.dart';

import '../fakes/fake_testimonies_repository.dart';

final GlobalKey _shotKey = GlobalKey();

List<Testimony> _items() => [
  Testimony(
    id: 't1',
    title: '11 years of stomach pain, healed',
    story:
        'For eleven years I could not eat without pain. During the Sunday service the pastor prayed '
        'for the sick and I felt warmth in my stomach. That night I ate a full meal for the first time.',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    hearts: 12,
    thumbs: 4,
  ),
  Testimony(
    id: 't2',
    title: 'A job after two years',
    story: 'We prayed as a family and the call came on Monday.',
    createdAt: DateTime.now().subtract(const Duration(days: 9)),
    hearts: 3,
  ),
];

Future<FakeTestimoniesRepository> _pump(
  WidgetTester tester, {
  String initial = '/testimonies',
  String? userId = 'u1',
  Size size = const Size(412, 915),
  FakeTestimoniesRepository? repo,
  ThemeData? theme,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeTestimoniesRepository fake = repo ?? (FakeTestimoniesRepository()..items = _items());
  final GoRouter router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/testimonies', builder: (_, _) => const TestimoniesScreen()),
      GoRoute(
        path: '/testimonies/:id',
        builder: (_, state) => TestimonyDetailScreen(testimonyId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const Scaffold(body: Text('LOGIN SCREEN'))),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        testimoniesRepositoryProvider.overrideWithValue(fake),
        signedInUserIdProvider.overrideWithValue(userId),
      ],
      child: MaterialApp.router(
        theme: theme ?? AppTheme.light,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        builder: (_, child) => RepaintBoundary(key: _shotKey, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

Finder _count(String tooltip) => find.descendant(of: find.byTooltip(tooltip), matching: find.byType(Text));

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('the feed shows title, excerpt and counts', (tester) async {
    await _pump(tester);
    expect(find.text('11 years of stomach pain, healed'), findsOneWidget);
    expect(find.textContaining('For eleven years'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the feed explains when there are none', (tester) async {
    await _pump(tester, repo: FakeTestimoniesRepository());
    expect(find.text('Testimonies from the church will appear here.'), findsOneWidget);
  });

  testWidgets('a testimony opens in full', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('11 years of stomach pain, healed'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ate a full meal for the first time'), findsOneWidget);
    expect(find.byTooltip('Love this'), findsOneWidget);
  });

  testWidgets('tapping heart adds one and highlights it', (tester) async {
    final FakeTestimoniesRepository repo = await _pump(tester, initial: '/testimonies/t1');
    await tester.tap(find.byTooltip('Love this'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['react:t1:heart']);
    expect(tester.widget<Text>(_count('Love this')).data, '13');
    expect(find.bySemanticsLabel(RegExp('Love this, 13, selected')), findsOneWidget);
  });

  testWidgets('tapping heart again takes it back', (tester) async {
    final FakeTestimoniesRepository repo = FakeTestimoniesRepository()
      ..items = [_items().first.copyWith(myReaction: ReactionKind.heart)];
    await _pump(tester, initial: '/testimonies/t1', repo: repo);
    await tester.tap(find.byTooltip('Love this'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['react:t1:none']);
    expect(tester.widget<Text>(_count('Love this')).data, '11');
  });

  testWidgets('switching from heart to thumbs moves the count', (tester) async {
    final FakeTestimoniesRepository repo = FakeTestimoniesRepository()
      ..items = [_items().first.copyWith(myReaction: ReactionKind.heart)];
    await _pump(tester, initial: '/testimonies/t1', repo: repo);
    await tester.tap(find.byTooltip('This encouraged me'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['react:t1:thumbs_up']);
    expect(tester.widget<Text>(_count('Love this')).data, '11');
    expect(tester.widget<Text>(_count('This encouraged me')).data, '5');
  });

  testWidgets('reactions ignore taps while saving', (tester) async {
    final FakeTestimoniesRepository repo = FakeTestimoniesRepository()
      ..items = _items()
      ..reactGate = Completer<void>();
    await _pump(tester, initial: '/testimonies/t1', repo: repo);
    await tester.tap(find.byTooltip('Love this'));
    await tester.pump();
    await tester.tap(find.byTooltip('Love this'));
    await tester.pump();
    repo.reactGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.calls, ['react:t1:heart']);
  });

  testWidgets('a failed reaction rolls back', (tester) async {
    final FakeTestimoniesRepository repo = FakeTestimoniesRepository()
      ..items = _items()
      ..reactFailure = const Failure.network(message: 'No connection. Try again.');
    await _pump(tester, initial: '/testimonies/t1', repo: repo);
    await tester.tap(find.byTooltip('Love this'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_count('Love this')).data, '12');
    expect(find.text('No connection. Try again.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the toast leave
  });

  testWidgets('signed out, reacting goes to sign-in', (tester) async {
    final FakeTestimoniesRepository repo = await _pump(tester, initial: '/testimonies/t1', userId: null);
    await tester.tap(find.byTooltip('Love this'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN SCREEN'), findsOneWidget);
    expect(repo.calls, isEmpty);
  });

  testWidgets('a testimony without a picture still looks finished', (tester) async {
    final FakeTestimoniesRepository repo = FakeTestimoniesRepository()
      ..items = [
        Testimony(
          id: 'long',
          title: List.filled(14, 'Faithful').join(' '),
          story: 'Thank you Lord. ' * 250,
          createdAt: DateTime.now(),
        ),
      ];
    await _pump(tester, repo: repo, size: const Size(360, 780));
    expect(tester.takeException(), isNull);
    await tester.tap(find.textContaining('Faithful Faithful').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('screenshot', (tester) async {
    final String dir = '${Directory.systemTemp.path}/testimony_shots';
    Directory(dir).createSync(recursive: true);
    await tester.runAsync(_loadFonts);
    final ThemeData theme = AppTheme.light.copyWith(textTheme: AppTheme.light.textTheme.apply(fontFamily: 'Segoe'));
    Future<void> shot(String name) async {
      final RenderRepaintBoundary boundary = tester.renderObject(find.byKey(_shotKey));
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
    }

    for (final Size size in const [Size(360, 780), Size(412, 915)]) {
      final String w = '${size.width.toInt()}';
      final FakeTestimoniesRepository repo = FakeTestimoniesRepository()
        ..items = [_items().first.copyWith(myReaction: ReactionKind.heart), _items().last];
      await _pump(tester, size: size, theme: theme, repo: repo);
      await shot('testimonies_feed_$w');
      await tester.tap(find.text('11 years of stomach pain, healed'));
      await tester.pumpAndSettle();
      await shot('testimony_detail_$w');
      await tester.pumpWidget(const SizedBox());
    }
    // ignore: avoid_print
    print('screenshots: $dir');
  });
}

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
    await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(Future.value(ByteData.sublistView(lucide.readAsBytesSync())))).load();
  }
  for (final String face in const ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final File file = File('C:/Windows/Fonts/$face');
    if (file.existsSync()) {
      await (FontLoader('Segoe')..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())))).load();
    }
  }
}
