import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/testimony_tracker_repository_impl.dart';
import '../../domain/entities/community_testimony.dart';

part 'testimonies_for_review_provider.g.dart';

/// Admin-only in practice — RLS returns every public-marked testimony
/// (pending and approved alike); a non-admin gets an empty list back,
/// not an error.
@riverpod
Future<List<CommunityTestimony>> testimoniesForReview(Ref ref) async {
  final repository = ref.watch(testimonyTrackerRepositoryProvider);
  final result = await repository.getTestimoniesForReview();
  return result.fold((failure) => throw failure, (data) => data);
}
