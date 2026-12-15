import 'dart:async';

import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/testimonies/domain/entities/testimony.dart';
import 'package:kingdom_platform/features/testimonies/domain/repositories/testimonies_repository.dart';

/// Records what screens ask for as short strings and returns what the test
/// set up.
class FakeTestimoniesRepository implements TestimoniesRepository {
  List<Testimony> items = [];
  List<Testimony> everything = [];
  Failure? reactFailure;
  Failure? saveFailure;
  Completer<void>? reactGate;
  final List<String> calls = [];
  final List<String> reads = [];

  @override
  Future<Result<List<Testimony>>> published({int limit = 30}) async {
    reads.add('published');
    return Result.success(items.take(limit).toList());
  }

  @override
  Future<Result<Testimony?>> testimony(String id) async {
    reads.add('testimony:$id');
    return Result.success([...items, ...everything].where((t) => t.id == id).firstOrNull);
  }

  @override
  Future<Result<void>> react(String testimonyId, String userId, ReactionKind? kind) async {
    calls.add('react:$testimonyId:${kind?.dbValue ?? 'none'}');
    await reactGate?.future;
    final Failure? failure = reactFailure;
    if (failure != null) return Result.failure(failure);
    items = [for (final t in items) t.id == testimonyId ? t.withReaction(kind) : t];
    return const Result.success(null);
  }

  @override
  Future<Result<List<Testimony>>> all() async => Result.success(everything);

  @override
  Future<Result<void>> save(TestimonyDraft draft, {String? authorId}) async {
    calls.add('save:${draft.title.trim()}:pub=${draft.isPublished}');
    final Failure? failure = saveFailure;
    return failure == null ? const Result.success(null) : Result.failure(failure);
  }

  @override
  Future<Result<void>> delete(String id) async {
    calls.add('delete:$id');
    return const Result.success(null);
  }

  @override
  Future<Result<void>> setPublished(String id, {required bool published}) async {
    calls.add('publish:$id:$published');
    return const Result.success(null);
  }
}
