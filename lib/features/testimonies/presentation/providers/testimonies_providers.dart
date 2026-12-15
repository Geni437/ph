import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../data/repositories/testimonies_repository_impl.dart';
import '../../domain/entities/testimony.dart';

part 'testimonies_providers.g.dart';

T _unwrap<T>(Result<T> result) => switch (result) {
  Success<T>(:final data) => data,
  ResultFailure<T>(:final failure) => throw failure,
};

/// Published testimonies, newest first (Home shows the first five).
@riverpod
Future<List<Testimony>> publishedTestimonies(Ref ref) async {
  // The member's own reaction comes from the session: reload when it changes.
  ref.watch(signedInUserIdProvider);
  return _unwrap(await ref.watch(testimoniesRepositoryProvider).published());
}

/// One testimony with its counts and the member's reaction.
@riverpod
Future<Testimony?> testimonyDetail(Ref ref, String testimonyId) async {
  ref.watch(signedInUserIdProvider);
  return _unwrap(await ref.watch(testimoniesRepositoryProvider).testimony(testimonyId));
}

/// Every testimony, drafts included — the admin Testimonies page.
@riverpod
Future<List<Testimony>> adminTestimonies(Ref ref) async =>
    _unwrap(await ref.watch(testimoniesRepositoryProvider).all());
