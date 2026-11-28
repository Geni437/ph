import 'package:drift/drift.dart';

/// --- Content mirrors (global, no user scoping — refreshed wholesale
/// from Supabase, read-first-then-background-refresh) ---

class CachedCourses extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isPublished => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedLessons extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  IntColumn get sortOrder => integer()();
  TextColumn get scriptureReference => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Keyed by normalized book/chapter (not a raw citation string) — the
/// same key `VerseHighlight`/`StudyNote` already use, so a chapter
/// cached from Bible Study's Scripture step and from the standalone
/// Bible reader is the same row.
class CachedScripturePassages extends Table {
  TextColumn get book => text()();
  IntColumn get chapter => integer()();

  /// The full `ScripturePassage` (reference/translation/verses),
  /// serialized — simplest fit for a passage's nested verse list rather
  /// than a second child table.
  TextColumn get passageJson => text()();

  @override
  Set<Column> get primaryKey => {book, chapter};
}

/// One row per sermon, the full `Sermon` serialized — "podcasts" are
/// sermons filtered client-side (see `Sermon.hasAudio`), not a separate
/// content type, so there's no separate cached-podcast-episodes table.
class CachedSermons extends Table {
  TextColumn get id => text()();
  TextColumn get sermonJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// --- User-generated mirrors (every row carries `userId` — unlike
/// `LocalCacheStore`'s global-only keys, this is what prevents one
/// account's cached data leaking into another's on a shared device) ---

class LocalStudyNotes extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get lessonId => text().nullable()();
  TextColumn get book => text().nullable()();
  IntColumn get chapter => integer().nullable()();
  IntColumn get verse => integer().nullable()();
  TextColumn get noteText => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalVerseHighlights extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get book => text()();
  IntColumn get chapter => integer()();
  IntColumn get verse => integer()();
  TextColumn get color => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalSermonProgress extends Table {
  TextColumn get userId => text()();
  TextColumn get sermonId => text()();
  IntColumn get positionSeconds => integer()();
  IntColumn get durationSeconds => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId, sermonId};
}

class LocalLessonCompletion extends Table {
  TextColumn get userId => text()();
  TextColumn get lessonId => text()();
  BoolColumn get completed => boolean()();

  @override
  Set<Column> get primaryKey => {userId, lessonId};
}

/// --- Outbox: mutations made offline, queued for replay once
/// `isOnlineProvider` flips true (see `SyncWorker`) ---

class PendingMutations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get operation => text()();
  TextColumn get payloadJson => text()();
  TextColumn get userId => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
}
