import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/db/app_database.dart';
import 'package:kingdom_platform/core/sync/sync_worker.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('drains a pending mutation on successful replay', () async {
    await db.enqueueMutation(
      entityType: 'verse_highlight',
      entityId: 'John-3-16',
      operation: 'set',
      payload: {'book': 'John', 'chapter': 3, 'verse': 16},
      userId: 'u1',
    );

    final List<String> replayedOperations = [];
    final worker = SyncWorker(db, {
      'verse_highlight': (operation, payload) async {
        replayedOperations.add(operation);
      },
    });

    await worker.drainOutbox();

    expect(replayedOperations, ['set']);
    expect(await db.select(db.pendingMutations).get(), isEmpty);
  });

  test('leaves an entity type with no registered replayer untouched', () async {
    await db.enqueueMutation(
      entityType: 'study_note',
      entityId: 'n1',
      operation: 'set',
      payload: {'noteText': 'hello'},
      userId: 'u1',
    );

    final worker = SyncWorker(db, {});
    await worker.drainOutbox();

    expect(await db.select(db.pendingMutations).get(), hasLength(1));
  });

  test('a failed replay stays queued with retryCount and lastError recorded', () async {
    await db.enqueueMutation(
      entityType: 'verse_highlight',
      entityId: 'John-3-16',
      operation: 'set',
      payload: {},
      userId: 'u1',
    );

    final worker = SyncWorker(db, {
      'verse_highlight': (operation, payload) async {
        throw Exception('server unreachable');
      },
    });

    await worker.drainOutbox();

    final remaining = await db.select(db.pendingMutations).getSingle();
    expect(remaining.retryCount, 1);
    expect(remaining.lastError, contains('server unreachable'));
  });

  test('retrying again after another failure increments retryCount further', () async {
    await db.enqueueMutation(
      entityType: 'verse_highlight',
      entityId: 'John-3-16',
      operation: 'set',
      payload: {},
      userId: 'u1',
    );
    final worker = SyncWorker(db, {
      'verse_highlight': (operation, payload) async {
        throw Exception('still down');
      },
    });

    await worker.drainOutbox();
    await worker.drainOutbox();

    final remaining = await db.select(db.pendingMutations).getSingle();
    expect(remaining.retryCount, 2);
  });

  test('drains multiple pending mutations in order', () async {
    await db.enqueueMutation(
      entityType: 'verse_highlight',
      entityId: 'a',
      operation: 'set',
      payload: {'label': 'first'},
      userId: 'u1',
    );
    await db.enqueueMutation(
      entityType: 'verse_highlight',
      entityId: 'b',
      operation: 'set',
      payload: {'label': 'second'},
      userId: 'u1',
    );

    final List<String> order = [];
    final worker = SyncWorker(db, {
      'verse_highlight': (operation, payload) async {
        order.add(payload['label'] as String);
      },
    });

    await worker.drainOutbox();

    expect(order, ['first', 'second']);
    expect(await db.select(db.pendingMutations).get(), isEmpty);
  });
}
