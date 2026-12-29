import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/bible_study_desktop_screen.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_classes_panel.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/live_classes_providers.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/bible_study_resource.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_panel.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_providers.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';

import '../../features/bible_study/fakes/fake_bible_study_repository.dart';
import 'fake_resources_repository.dart';
import 'live_classes/fake_live_classes_repository.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late FakeBibleStudyRepository study;
  late FakeResourcesRepository resources;
  String? courseDeletedWhenFilesRemoved = 'not called';

  Future<void> pump(WidgetTester tester, {bool deleteFails = false}) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    study = deleteFails ? _DeleteFails() : FakeBibleStudyRepository();
    resources = _OrderCheckingResources(() => courseDeletedWhenFilesRemoved = study.lastDeletedCourseId)
      ..items.addAll(const [
        BibleStudyResource(id: 'r1', courseId: 'c1', kind: ResourceKind.pdf, title: 'Workbook', url: 'https://x.test/a.pdf', sortOrder: 0),
        BibleStudyResource(id: 'r2', courseId: 'c1', lessonId: 'l1', kind: ResourceKind.video, title: 'Teaching', url: 'https://x.test/v', mediaId: 'm1', sortOrder: 1),
      ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        bibleStudyRepositoryProvider.overrideWithValue(study),
        resourcesRepositoryProvider.overrideWithValue(resources),
        liveClassesRepositoryProvider.overrideWithValue(FakeLiveClassesRepository()),
      ],
      child: MaterialApp(theme: DesktopTheme.light, home: const Scaffold(body: BibleStudyDesktopScreen())),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('a course has Days and Resources tabs', (tester) async {
    await pump(tester);
    expect(find.text('Days'), findsWidgets);
    await tester.tap(find.text('Resources'));
    await tester.pumpAndSettle();
    expect(find.byType(ResourcesPanel), findsOneWidget);
    expect(find.text('Workbook'), findsOneWidget);
  });

  testWidgets('a course has a Live classes tab', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Live classes'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveClassesPanel), findsOneWidget);
    expect(find.text('No live classes yet'), findsOneWidget);
  });

  Future<void> deleteCourse(WidgetTester tester) async {
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
  }

  testWidgets('a deleted course takes its resource files with it, after the course is gone', (tester) async {
    await pump(tester);
    await deleteCourse(tester);
    expect(resources.calls, ['read:course:c1', 'files:r1,r2']);
    expect(courseDeletedWhenFilesRemoved, 'c1');
  });

  testWidgets('a course that fails to delete keeps its files', (tester) async {
    await pump(tester, deleteFails: true);
    await deleteCourse(tester);
    expect(resources.calls, ['read:course:c1']);
  });

  testWidgets('a deleted day takes its resource files with it', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(resources.calls, ['read:lesson:l1', 'files:r2']);
  });
}

class _OrderCheckingResources extends FakeResourcesRepository {
  _OrderCheckingResources(this.onCourseFiles);
  final void Function() onCourseFiles;

  @override
  Future<void> removeFiles(List<BibleStudyResource> rows) async {
    onCourseFiles();
    await super.removeFiles(rows);
  }
}

class _DeleteFails extends FakeBibleStudyRepository {
  @override
  Future<Result<void>> deleteCourse(String courseId) async => const Result.failure(Failure.network());
}
