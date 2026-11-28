import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/connectivity_provider.dart';
import '../../../../core/sync/sync_worker.dart';
import '../../data/repositories/verse_highlight_repository_impl.dart';
import '../../domain/entities/highlight_color.dart';

part 'verse_highlight_sync_provider.g.dart';

/// Wires `SyncWorker` to `isOnlineProvider`'s false→true transition,
/// registered for `verse_highlight` outbox rows — the concrete example
/// of the write-side outbox pattern (see `VerseHighlightRepositoryImpl`
/// for where a failed-while-offline write gets queued in the first
/// place). `keepAlive` so it's listening for the whole app session, not
/// just while a highlight-related screen happens to be mounted.
@Riverpod(keepAlive: true)
class VerseHighlightSync extends _$VerseHighlightSync {
  @override
  void build() {
    ref.listen(isOnlineProvider, (previous, next) {
      final bool wasOffline = previous?.value == false;
      final bool isNowOnline = next.value == true;
      if (wasOffline && isNowOnline) unawaited(_drain());
    });
  }

  Future<void> _drain() async {
    final db = ref.read(appDatabaseProvider);
    final repository = ref.read(verseHighlightRepositoryProvider);
    final worker = SyncWorker(db, {
      'verse_highlight': (operation, payload) async {
        final result = operation == 'delete'
            ? await repository.removeHighlight(
                userId: payload['userId'] as String,
                book: payload['book'] as String,
                chapter: payload['chapter'] as int,
                verse: payload['verse'] as int,
              )
            : await repository.setHighlight(
                userId: payload['userId'] as String,
                book: payload['book'] as String,
                chapter: payload['chapter'] as int,
                verse: payload['verse'] as int,
                color: HighlightColor.fromRaw(payload['color'] as String),
              );
        if (result.isFailure) throw result.failureOrNull!;
      },
    });
    await worker.drainOutbox();
  }
}
