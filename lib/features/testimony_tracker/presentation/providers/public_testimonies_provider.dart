import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/testimony_tracker_repository_impl.dart';
import '../../domain/entities/community_testimony.dart';

part 'public_testimonies_provider.g.dart';

/// The church-wide feed — RLS guarantees every row here is public and
/// approved, regardless of the caller's role.
@riverpod
Future<List<CommunityTestimony>> publicTestimonies(Ref ref) async {
  final repository = ref.watch(testimonyTrackerRepositoryProvider);
  final result = await repository.getPublicTestimonies();
  return result.fold((failure) => throw failure, (data) => data);
}
