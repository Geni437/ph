import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_class.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_classes_panel.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_classes_providers.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_lesson.dart';

import 'fake_live_classes_repository.dart';

AdminLiveClass cls(String id, String title, AdminClassStatus status, {String lesson = 'l1'}) => AdminLiveClass(
      id: id, courseId: 'c1', lessonId: lesson, title: title,
      startsAt: DateTime(2026, 12, 30, 19), minutes: 60, status: status,
    );

BibleStudyLesson day(String id, int order) => BibleStudyLesson(id: id, courseId: 'c1', title: 'Day title $id', body: 'b', sortOrder: order);

Future<(FakeLiveClassesRepository, List<String>)> pump(WidgetTester tester, {List<AdminLiveClass> items = const []}) async {
  await tester.binding.setSurfaceSize(const Size(1200, 800));
  final FakeLiveClassesRepository repo = FakeLiveClassesRepository()..items.addAll(items);
  final List<String> opened = [];
  await tester.pumpWidget(ProviderScope(
    overrides: [liveClassesRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      theme: DesktopTheme.light,
      home: Scaffold(
        body: LiveClassesPanel(
          courseId: 'c1',
          days: [day('l1', 0), day('l2', 1)],
          onOpenClassroom: (c) => opened.add(c.id),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return (repo, opened);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('an empty course says so and offers to schedule', (tester) async {
    await pump(tester);
    expect(find.text('No live classes yet'), findsOneWidget);
    expect(find.text('Schedule class'), findsOneWidget);
  });

  testWidgets('classes show their day, time, length and status', (tester) async {
    await pump(tester, items: [
      cls('a', 'Prayer basics', AdminClassStatus.scheduled, lesson: 'l2'),
      cls('b', 'Opening night', AdminClassStatus.ended),
    ]);
    expect(find.text('Prayer basics'), findsOneWidget);
    expect(find.textContaining('Day 2 · Wed 30 Dec, 19:00 · 60 min'), findsOneWidget);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('Ended'), findsOneWidget);
    // Only a class still to come or on air opens the classroom.
    expect(find.text('Open classroom'), findsOneWidget);
  });

  testWidgets('scheduling needs a day, then saves it', (tester) async {
    final (repo, _) = await pump(tester);
    await tester.tap(find.text('Schedule class'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Prayer basics');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Choose the day'), findsOneWidget);
    expect(repo.calls, isEmpty);
    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Day 2: Day title l2').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Minutes'), '1000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Between 5 and 480 minutes'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Minutes'), '45');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['create:l2:Prayer basics:45']);
    expect(find.text('Prayer basics'), findsOneWidget);
  });

  testWidgets('cancelling asks first, then cancels', (tester) async {
    final (repo, _) = await pump(tester, items: [cls('a', 'Prayer basics', AdminClassStatus.scheduled)]);
    await tester.tap(find.byTooltip('Cancel Prayer basics'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this class?'), findsOneWidget);
    await tester.tap(find.text('Cancel class'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['cancel:a']);
  });

  testWidgets('open classroom hands over the class', (tester) async {
    final (_, opened) = await pump(tester, items: [cls('a', 'Prayer basics', AdminClassStatus.live)]);
    expect(find.text('Live now'), findsOneWidget);
    await tester.tap(find.text('Open classroom'));
    expect(opened, ['a']);
  });
}
