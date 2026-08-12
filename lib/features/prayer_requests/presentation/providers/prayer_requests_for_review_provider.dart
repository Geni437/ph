import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/prayer_requests_repository_impl.dart';
import '../../domain/entities/admin_prayer_request.dart';

part 'prayer_requests_for_review_provider.g.dart';

/// Leader-only-or-admin in practice — RLS returns rows only for a
/// ministry the caller actually leads, plus every row for an admin; a
/// plain member gets an empty list back, not an error.
@riverpod
Future<List<AdminPrayerRequest>> prayerRequestsForReview(Ref ref) async {
  final repository = ref.watch(prayerRequestsRepositoryProvider);
  final result = await repository.getPrayerRequestsForReview();
  return result.fold((failure) => throw failure, (data) => data);
}
