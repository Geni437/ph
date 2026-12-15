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
import 'package:kingdom_platform/features/prayer/data/repositories/prayer_repository_impl.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/prayer_request.dart';
import 'package:kingdom_platform/features/prayer/domain/entities/prayer_wall_post.dart';
import 'package:kingdom_platform/features/prayer/presentation/screens/prayer_screen.dart';
import 'package:kingdom_platform/features/prayer/presentation/widgets/prayer_wall_card.dart';

import '../fakes/fake_prayer_repository.dart';

final DateTime _now = DateTime.now();
final GlobalKey _shotKey = GlobalKey();

List<PrayerWallPost> _wall() => [
  PrayerWallPost(id: 'r1', message: 'Pray for my mother in hospital', createdAt: _now.subtract(const Duration(hours: 2)), displayName: 'Jane', prayedCount: 3),
  PrayerWallPost(id: 'r2', message: 'A new job before January', createdAt: _now.subtract(const Duration(days: 1)), prayedCount: 1, isMine: true),
  PrayerWallPost(id: 'r3', message: 'Thank you for healing my son', createdAt: _now.subtract(const Duration(days: 3)), displayName: 'Thomas', status: PrayerStatus.answered),
];

List<PrayerRequest> _mine() => [
  PrayerRequest(id: 'm1', message: 'A new job before January', createdAt: _now.subtract(const Duration(days: 1)), shareOnWall: true, isAnonymous: true, prayedCount: 1),
  PrayerRequest(
    id: 'm2',
    message: 'Peace in our home',
    createdAt: _now.subtract(const Duration(days: 9)),
    status: PrayerStatus.answered,
    adminReply: 'We prayed with you on Sunday. God is faithful.',
    repliedAt: _now.subtract(const Duration(days: 7)),
  ),
];

Future<FakePrayerRepository> _pump(
  WidgetTester tester, {
  String? userId = 'u1',
  PrayerTab tab = PrayerTab.wall,
  Size size = const Size(412, 915),
  FakePrayerRepository? repo,
  ThemeData? theme,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakePrayerRepository fake = repo ?? (FakePrayerRepository()
    ..wallPosts = _wall()
    ..mine = _mine());
  final GoRouter router = GoRouter(
    initialLocation: '/prayer',
    routes: [
      GoRoute(path: '/prayer', builder: (_, _) => PrayerScreen(initialTab: tab)),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const Scaffold(body: Text('LOGIN SCREEN'))),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prayerRepositoryProvider.overrideWithValue(fake),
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

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('the wall shows names, hides anonymous ones, and counts prayers', (tester) async {
    await _pump(tester);
    expect(find.text('Jane'), findsOneWidget);
    expect(find.text('Anonymous'), findsNothing); // r2 is mine → "You"
    expect(find.text('You'), findsOneWidget);
    expect(find.text('Pray for my mother in hospital'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Answered'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an anonymous post from someone else says Anonymous', (tester) async {
    final FakePrayerRepository repo = FakePrayerRepository()
      ..wallPosts = [PrayerWallPost(id: 'a', message: 'Healing', createdAt: _now)];
    await _pump(tester, repo: repo);
    expect(find.text('Anonymous'), findsOneWidget);
  });

  testWidgets('I prayed marks the post and adds one', (tester) async {
    final FakePrayerRepository repo = await _pump(tester);
    await tester.tap(find.widgetWithText(InkWell, 'I prayed').first);
    await tester.pumpAndSettle();
    expect(find.text('You prayed'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(repo.calls, ['prayed:r1:true']);
  });

  testWidgets('I prayed ignores taps while saving', (tester) async {
    final FakePrayerRepository repo = FakePrayerRepository()
      ..wallPosts = _wall()
      ..prayedGate = Completer<void>();
    await _pump(tester, repo: repo);
    await tester.tap(find.widgetWithText(InkWell, 'I prayed').first);
    await tester.pump();
    await tester.tap(find.widgetWithText(InkWell, 'You prayed').first);
    await tester.pump();
    repo.prayedGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.calls, ['prayed:r1:true']);
    expect(find.text('You prayed'), findsOneWidget);
  });

  testWidgets('asking anonymously for the wall sends both choices', (tester) async {
    final FakePrayerRepository repo = await _pump(tester);
    await tester.tap(find.text('Ask for prayer'));
    await tester.pumpAndSettle();
    expect(find.text('How can we pray for you?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Healing for my son');
    await tester.tap(find.text('Anonymous'));
    await tester.pump();
    expect(find.text('Hidden from other members; only the pastors see your name'), findsOneWidget);
    await tester.tap(find.text('Also share on the prayer wall'));
    await tester.pump();
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();
    expect(repo.calls, contains('ask:Healing for my son:anon=true:wall=true'));
    expect(find.text("We're praying with you"), findsOneWidget);
    expect(find.text('You\'ll find it under My requests.'), findsOneWidget);
  });

  testWidgets('closing the sheet after sending still shows the new request', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Ask for prayer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Strength for my exams');
    await tester.pump();
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();
    expect(find.text("We're praying with you"), findsOneWidget);
    await tester.tapAt(const Offset(200, 20)); // outside the sheet, instead of Done
    await tester.pumpAndSettle();
    expect(find.text('Strength for my exams'), findsOneWidget);
  });

  testWidgets('the send button waits for a message', (tester) async {
    final FakePrayerRepository repo = await _pump(tester);
    await tester.tap(find.text('Ask for prayer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    expect(find.text('How can we pray for you?'), findsOneWidget);
  });

  testWidgets('my requests show status and the pastors reply', (tester) async {
    await _pump(tester, tab: PrayerTab.mine);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Answered'), findsOneWidget);
    expect(find.text('From the pastors'), findsOneWidget);
    expect(find.text('We prayed with you on Sunday. God is faithful.'), findsOneWidget);
    expect(find.textContaining('Shared on the wall'), findsOneWidget);
  });

  testWidgets('withdrawing an answered request explains why', (tester) async {
    final FakePrayerRepository repo = FakePrayerRepository()
      ..mine = _mine()
      ..withdrawFailure = const Failure.validation(message: 'This request was already answered, so it stays.');
    await _pump(tester, tab: PrayerTab.mine, repo: repo);
    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();
    expect(find.text('Withdraw this request?'), findsOneWidget);
    await tester.tap(find.text('Withdraw').last);
    await tester.pumpAndSettle();
    expect(repo.calls, ['withdraw:m1']);
    expect(find.text('This request was already answered, so it stays.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('signed out, asking for prayer goes to sign-in', (tester) async {
    await _pump(tester, userId: null);
    expect(find.text('Sign in to see the prayer wall and pray for others.'), findsOneWidget);
    await tester.tap(find.text('Ask for prayer'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN SCREEN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signed out, my requests asks to sign in', (tester) async {
    await _pump(tester, userId: null, tab: PrayerTab.mine);
    expect(find.text('Sign in to ask for prayer and follow your requests.'), findsOneWidget);
  });

  testWidgets('empty wall and empty requests say what to do', (tester) async {
    await _pump(tester, repo: FakePrayerRepository());
    expect(find.text('No one has shared a request yet. Be the first to ask for prayer.'), findsOneWidget);
    await tester.tap(find.text('My requests'));
    await tester.pumpAndSettle();
    expect(find.text("You haven't asked for prayer yet."), findsOneWidget);
  });

  testWidgets('a very long request fits its card', (tester) async {
    final FakePrayerRepository repo = FakePrayerRepository()
      ..wallPosts = [PrayerWallPost(id: 'long', message: List.filled(500, 'pray').join(' ').substring(0, 2000), createdAt: _now, displayName: 'Jane')];
    await _pump(tester, repo: repo, size: const Size(360, 780));
    expect(tester.takeException(), isNull);
    expect(find.text('Read more'), findsOneWidget);
    await tester.tap(find.text('Read more'));
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens on My requests from the profile link', (tester) async {
    await _pump(tester, tab: PrayerTab.mine);
    expect(find.text('Peace in our home'), findsOneWidget);
    expect(find.text('Pray for my mother in hospital'), findsNothing);
  });

  testWidgets('Ask for prayer is a compact button low on the right', (tester) async {
    await _pump(tester);
    final Rect r = tester.getRect(find.ancestor(of: find.text('Ask for prayer'), matching: find.byType(FloatingActionButton)));
    expect(r.height, lessThanOrEqualTo(48));
    expect(r.width, lessThan(412 * 0.7)); // a pill, not a full-width bar
    expect(r.center.dx, greaterThan(412 / 2));
    expect(r.bottom, greaterThan(915 - 40));
  });

  testWidgets('the keyboard never hides what you type or the Send button', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Ask for prayer'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Line one\nLine two\nLine three\nLine four\nLine five');
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    const double keyboardTop = 915 - 340;
    final Rect field = tester.getRect(find.byType(TextField));
    expect(field.top, greaterThanOrEqualTo(0));
    expect(field.bottom, lessThanOrEqualTo(keyboardTop));
    final Rect send = tester.getRect(find.text('Send request'));
    expect(send.bottom, lessThanOrEqualTo(keyboardTop));
    expect(tester.takeException(), isNull);
  });

  testWidgets('wall cards are compact so several fit on screen', (tester) async {
    await _pump(tester);
    final Rect first = tester.getRect(find.byType(PrayerWallCard).first);
    expect(first.height, lessThanOrEqualTo(120));
  });

  testWidgets('screenshot', (tester) async {
    final String dir = '${Directory.systemTemp.path}/prayer_shots';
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
      await _pump(tester, size: size, theme: theme);
      await shot('prayer_wall_$w');
      await tester.tap(find.text('My requests'));
      await tester.pumpAndSettle();
      await shot('prayer_mine_$w');
      await tester.tap(find.text('Ask for prayer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anonymous'));
      await tester.pumpAndSettle();
      await shot('prayer_ask_$w');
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
