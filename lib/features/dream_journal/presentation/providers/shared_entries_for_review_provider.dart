import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/dream_journal_repository_impl.dart';
import '../../domain/entities/admin_dream_entry.dart';

part 'shared_entries_for_review_provider.g.dart';

/// Admin-only in practice — RLS returns rows only where `is_shared`
/// is true; a non-admin gets an empty list back, not an error.
@riverpod
Future<List<AdminDreamEntry>> sharedEntriesForReview(Ref ref) async {
  final repository = ref.watch(dreamJournalRepositoryProvider);
  final result = await repository.getSharedEntriesForReview();
  return result.fold((failure) => throw failure, (data) => data);
}
