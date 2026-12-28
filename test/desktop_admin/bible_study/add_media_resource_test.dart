import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/add_media_resource.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/resources/bible_study_resource.dart';

import 'fake_resources_repository.dart';

class Paused implements Exception {}

/// Audio and video: the media item and the resource row exist before any
/// bytes go, so an upload resumed after a restart still lands on its row,
/// and an upload that fails for good leaves nothing behind.
void main() {
  late FakeResourcesRepository repo;
  late List<String> log;
  late Completer<void> upload;

  Future<MediaResourceAdd> add() => addMediaResource(
    repo: repo,
    createItem: (title) async {
      log.add('item:$title');
      return 'm1';
    },
    uploadInto: (id) {
      log.add('upload:$id');
      return upload.future;
    },
    deleteItem: (id) async => log.add('delete-item:$id'),
    keepOnError: (e) => e is Paused,
    mediaBase: 'https://media.test',
    courseId: 'c1',
    lessonId: 'l1',
    kind: ResourceKind.video,
    title: 'Teaching',
    sortOrder: 3,
  );

  setUp(() {
    repo = FakeResourcesRepository();
    log = [];
    upload = Completer<void>();
  });

  test('the row points at the media item before the upload starts', () async {
    final a = await add();
    expect(log, ['item:Teaching', 'upload:m1']);
    expect(a.resource.mediaId, 'm1');
    expect(a.resource.url, 'https://media.test/api/media/m1');
    expect(repo.calls, ['create:video:Teaching:https://media.test/api/media/m1:l1']);
    upload.complete();
    await a.upload;
    expect(repo.calls.length, 1);
  });

  test('a row that cannot be saved removes the media item it made', () async {
    repo.failCreate = true;
    await expectLater(add(), throwsException);
    expect(log, ['item:Teaching', 'delete-item:m1']);
  });

  test('an upload that fails for good removes the row and its media', () async {
    final a = await add();
    upload.completeError(Exception('refused'));
    await expectLater(a.upload, throwsException);
    expect(repo.calls.last, 'delete:${a.resource.id}');
  });

  test('a paused upload keeps both, so it can resume', () async {
    final a = await add();
    upload.completeError(Paused());
    await expectLater(a.upload, throwsA(isA<Paused>()));
    expect(repo.calls.where((c) => c.startsWith('delete')), isEmpty);
  });
}
