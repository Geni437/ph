import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/app_database.dart';

typedef MutationReplayer =
    Future<void> Function(String operation, Map<String, dynamic> payload);

/// Drains `PendingMutations` (the offline write-outbox) against the real
/// Supabase repository methods, once back online. FIFO, one at a time —
/// a church-scale write volume never needs anything more sophisticated.
/// A failed replay is left in the outbox with its retry count/error
/// recorded, for the *next* online transition to try again — no
/// aggressive immediate-retry loop.
///
/// `replayers` maps an outbox row's `entityType` to the function that
/// actually performs that mutation against Supabase — callers register
/// one per mutation kind they want offline-write support for (see
/// `VerseHighlightSync` for the real wiring). An entity type with no
/// registered replayer is left untouched in the outbox rather than
/// silently dropped.
class SyncWorker {
  SyncWorker(this._db, this._replayers);

  final AppDatabase _db;
  final Map<String, MutationReplayer> _replayers;

  Future<void> drainOutbox() async {
    final List<PendingMutation> pending = await _db.select(_db.pendingMutations).get();
    for (final mutation in pending) {
      final MutationReplayer? replayer = _replayers[mutation.entityType];
      if (replayer == null) continue;
      await _replayOne(mutation, replayer);
    }
  }

  Future<void> _replayOne(PendingMutation mutation, MutationReplayer replayer) async {
    try {
      final payload = jsonDecode(mutation.payloadJson) as Map<String, dynamic>;
      await replayer(mutation.operation, payload);
      await (_db.delete(
        _db.pendingMutations,
      )..where((t) => t.id.equals(mutation.id))).go();
    } on Object catch (e) {
      await (_db.update(_db.pendingMutations)..where((t) => t.id.equals(mutation.id)))
          .write(
            PendingMutationsCompanion(
              retryCount: Value(mutation.retryCount + 1),
              lastError: Value(e.toString()),
            ),
          );
    }
  }
}
