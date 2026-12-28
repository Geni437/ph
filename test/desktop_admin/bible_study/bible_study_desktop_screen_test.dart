import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/bible_study_desktop_screen.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_panel.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/resources_providers.dart';
import 'package:kingdom_platform/desktop_admin/theme/desktop_theme.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';

import '../../features/bible_study/fakes/fake_bible_study_repository.dart';
import 'fake_resources_repository.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  late FakeBibleStudyRepository study;
  late FakeResourcesRepository resources;
  String? courseDeletedWhenFilesRemoved = 'not called';

  Future<void> pump(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 900));
    study = FakeBibleStudyRepository();
    resources = _OrderCheckingResources(() => courseDeletedWhenFilesRemoved = study.lastDeletedCourseId);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        bibleStudyRepositoryProvider.overrideWithValue(study),
        resourcesRepositoryProvider.overrideWithValue(resources),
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
    expect(find.text('No resources yet'), findsOneWidget);
  });

  testWidgets('deleting a course removes its resource files first', (tester) async {
    await pump(tester);
    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(resources.calls, ['files:course:c1']);
    expect(courseDeletedWhenFilesRemoved, isNull);
    expect(study.lastDeletedCourseId, 'c1');
  });

  testWidgets('deleting a day removes its resource files', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(resources.calls, ['files:lesson:l1']);
  });
}

class _OrderCheckingResources extends FakeResourcesRepository {
  _OrderCheckingResources(this.onCourseFiles);
  final void Function() onCourseFiles;

  @override
  Future<void> removeFilesForCourse(String courseId) async {
    onCourseFiles();
    await super.removeFilesForCourse(courseId);
  }
}
