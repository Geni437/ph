import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'tables.dart';

part 'app_database.g.dart';

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final Directory documentsDir = await getApplicationDocumentsDirectory();
    final File file = File('${documentsDir.path}/kingdom_platform_cache.sqlite');
    return NativeDatabase.createInBackground(file);
  });
}

/// The app's local cache/outbox database — content mirrors for offline
/// reading, user-generated mirrors for offline notes/highlights/
/// progress, and a `PendingMutations` outbox for offline writes. See
/// `lib/core/sync/sync_worker.dart` for how the outbox drains once back
/// online.
@DriftDatabase(
  tables: [
    CachedCourses,
    CachedLessons,
    CachedScripturePassages,
    CachedSermons,
    LocalStudyNotes,
    LocalVerseHighlights,
    LocalSermonProgress,
    LocalLessonCompletion,
    PendingMutations,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests — pass `NativeDatabase.memory()` rather than the real
  /// on-disk connection `_openConnection()` opens.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  /// Called on sign-out/account switch — clears every user-generated
  /// mirror table (and any of that user's still-pending outbox rows) so
  /// a shared device never shows one account's notes/highlights/progress
  /// to the next person who signs in. Content mirrors are left alone;
  /// they're global, not per-user.
  /// Queues a write made while offline for `SyncWorker` to replay once
  /// back online — called by a repository's write method when it
  /// catches a network failure rather than surfacing it, so the user's
  /// action isn't silently lost.
  Future<void> enqueueMutation({
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
    required String userId,
  }) {
    return into(pendingMutations).insert(
      PendingMutationsCompanion.insert(
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payloadJson: jsonEncode(payload),
        userId: userId,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> clearUserData(String userId) async {
    await batch((batch) {
      batch
        ..deleteWhere(localStudyNotes, (t) => t.userId.equals(userId))
        ..deleteWhere(localVerseHighlights, (t) => t.userId.equals(userId))
        ..deleteWhere(localSermonProgress, (t) => t.userId.equals(userId))
        ..deleteWhere(localLessonCompletion, (t) => t.userId.equals(userId))
        ..deleteWhere(pendingMutations, (t) => t.userId.equals(userId));
    });
  }
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
