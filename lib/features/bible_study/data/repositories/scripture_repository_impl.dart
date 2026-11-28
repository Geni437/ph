import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Expression;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/connectivity_provider.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/scripture_passage.dart';
import '../../domain/repositories/scripture_repository.dart';
import '../datasources/scripture_remote_datasource.dart';

part 'scripture_repository_impl.g.dart';

class ScriptureRepositoryImpl implements ScriptureRepository {
  ScriptureRepositoryImpl(this._dataSource, this._db, {required bool isOnline})
    : _isOnline = isOnline;

  final ScriptureRemoteDataSource _dataSource;
  final AppDatabase _db;
  final bool _isOnline;

  @override
  Future<Result<ScripturePassage>> getPassage(String reference) async {
    // Admins can enter multiple citations separated by `;`
    // (e.g. "Hebrews 11:1; James 2:17") — the API resolves one
    // reference per call, so only the first is fetched.
    final String firstReference = reference.split(';').first.trim();
    try {
      final json = await _dataSource.getPassageJson(firstReference);
      return Result.success(_passageFromJson(json));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  /// Local-first: a cached chapter returns immediately while a fresh
  /// copy refreshes in the background (same "return cached now, refresh
  /// in background" shape `LocalCacheStore.staleWhileRevalidate`
  /// established, ported to drift here since caching a specific
  /// chapter's fetch — not a `sermons`/`daily_verse`-style flat list —
  /// is exactly the relational lookup drift is for). Nothing cached and
  /// offline surfaces `Failure.cache` with a real "not downloaded yet"
  /// message rather than a generic network error.
  @override
  Future<Result<ScripturePassage>> getChapter(String book, int chapter) async {
    // The local cache is a pure optimization — if the on-device database
    // can't be read for any reason (a real, not merely theoretical, risk
    // on some devices), fall through to a normal network fetch rather
    // than letting a cache problem take down the whole method.
    final cachedRow = await _readCachedChapter(book, chapter);

    if (cachedRow != null) {
      unawaited(_refreshChapterInBackground(book, chapter));
      return Result.success(
        _passageFromJson(jsonDecode(cachedRow.passageJson) as Map<String, dynamic>),
      );
    }

    if (!_isOnline) {
      return const Result.failure(
        Failure.cache(message: "You're offline and this chapter isn't downloaded yet."),
      );
    }

    try {
      final json = await _dataSource.getPassageJson('$book $chapter');
      unawaited(_cacheChapter(book, chapter, json));
      return Result.success(_passageFromJson(json));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Future<CachedScripturePassage?> _readCachedChapter(String book, int chapter) async {
    try {
      return await (_db.select(_db.cachedScripturePassages)..where(
            (t) => Expression.and([t.book.equals(book), t.chapter.equals(chapter)]),
          ))
          .getSingleOrNull();
    } on Object {
      return null;
    }
  }

  /// Best-effort — the caller already has the cached value, so a failed
  /// refresh here (offline, API hiccup) is silently dropped rather than
  /// surfaced anywhere.
  Future<void> _refreshChapterInBackground(String book, int chapter) async {
    if (!_isOnline) return;
    try {
      final json = await _dataSource.getPassageJson('$book $chapter');
      await _cacheChapter(book, chapter, json);
    } on Object {
      // Ignored — see doc comment above.
    }
  }

  /// Best-effort — a failed cache write (same real-world native-database
  /// risk `_readCachedChapter` guards against) must never surface as an
  /// error for what is otherwise a successful fetch.
  Future<void> _cacheChapter(String book, int chapter, Map<String, dynamic> rawJson) async {
    try {
      await _db
          .into(_db.cachedScripturePassages)
          .insertOnConflictUpdate(
            CachedScripturePassagesCompanion.insert(
              book: book,
              chapter: chapter,
              passageJson: jsonEncode(rawJson),
            ),
          );
    } on Object {
      // Ignored — see doc comment above.
    }
  }

  ScripturePassage _passageFromJson(Map<String, dynamic> json) {
    final List<dynamic> rawVerses = json['verses'] as List<dynamic>? ?? [];
    return ScripturePassage(
      reference: json['reference'] as String? ?? '',
      translationName: json['translation_name'] as String? ?? '',
      verses: rawVerses
          .cast<Map<String, dynamic>>()
          .map(
            (row) => ScriptureVerse(
              number: row['verse'] as int,
              text: (row['text'] as String).trim(),
            ),
          )
          .toList(),
    );
  }
}

@riverpod
ScriptureRepository scriptureRepository(Ref ref) {
  final dio = ref.watch(dioClientProvider);
  final db = ref.watch(appDatabaseProvider);
  final bool isOnline = ref.watch(isOnlineProvider).value ?? true;
  return ScriptureRepositoryImpl(
    ScriptureRemoteDataSource(dio),
    db,
    isOnline: isOnline,
  );
}
