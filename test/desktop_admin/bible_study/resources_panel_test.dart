import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/bible_study_resource.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_panel.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_providers.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_lesson.dart';

import 'fake_resources_repository.dart';

BibleStudyResource res(String id, ResourceKind kind, String title, int order, {String? lesson}) =>
    BibleStudyResource(id: id, courseId: 'c1', lessonId: lesson, kind: kind, title: title, url: 'https://x.test/$id', sortOrder: order);

BibleStudyLesson day(String id, int order) => BibleStudyLesson(
      id: id, courseId: 'c1', title: 'Day title $id', body: 'b', sortOrder: order,
    );

Future<FakeResourcesRepository> pump(WidgetTester tester, {List<BibleStudyResource> items = const []}) async {
  await tester.binding.setSurfaceSize(const Size(1200, 800));
  final FakeResourcesRepository repo = FakeResourcesRepository()..items.addAll(items);
  await tester.pumpWidget(ProviderScope(
    overrides: [resourcesRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      theme: DesktopTheme.light,
      home: Scaffold(body: ResourcesPanel(courseId: 'c1', days: [day('l1', 0), day('l2', 1)])),
    ),
  ));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('resources show in order with where they belong', (tester) async {
    await pump(tester, items: [
      res('b', ResourceKind.video, 'Teaching video', 1, lesson: 'l2'),
      res('a', ResourceKind.pdf, 'Workbook', 0),
    ]);
    final double workbook = tester.getTopLeft(find.text('Workbook')).dy;
    final double video = tester.getTopLeft(find.text('Teaching video')).dy;
    expect(workbook, lessThan(video));
    expect(find.textContaining('Whole course'), findsOneWidget);
    expect(find.textContaining('Day 2'), findsOneWidget);
  });

  testWidgets('an empty course says so and offers to add', (tester) async {
    await pump(tester);
    expect(find.text('No resources yet'), findsOneWidget);
    expect(find.text('Add resource'), findsWidgets);
  });

  testWidgets('a link must be https', (tester) async {
    final FakeResourcesRepository repo = await pump(tester);
    await tester.tap(find.text('Add resource').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Link').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Reading plan');
    await tester.enterText(find.widgetWithText(TextFormField, 'Web address'), 'http://example.org');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Use an address that starts with https://'), findsOneWidget);
    expect(repo.calls, isEmpty);

    await tester.enterText(find.widgetWithText(TextFormField, 'Web address'), 'https://example.org');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['create:link:Reading plan:https://example.org:course']);
    expect(find.text('Reading plan'), findsOneWidget);
  });

  testWidgets('deleting asks first', (tester) async {
    final FakeResourcesRepository repo = await pump(tester, items: [res('a', ResourceKind.pdf, 'Workbook', 0)]);
    await tester.tap(find.byTooltip('Delete Workbook'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this resource?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    await tester.tap(find.byTooltip('Delete Workbook'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['delete:a']);
    expect(find.text('No resources yet'), findsOneWidget);
  });

  testWidgets('moving a resource down saves the new order', (tester) async {
    final FakeResourcesRepository repo = await pump(tester, items: [
      res('a', ResourceKind.pdf, 'Workbook', 0),
      res('b', ResourceKind.link, 'Reading', 1),
    ]);
    await tester.tap(find.byTooltip('Move Workbook down'));
    await tester.pumpAndSettle();
    expect(repo.calls, ['reorder:b,a']);
  });
}
