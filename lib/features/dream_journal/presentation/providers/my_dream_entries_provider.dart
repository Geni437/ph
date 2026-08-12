import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/dream_journal_repository_impl.dart';
import '../../domain/entities/dream_entry.dart';

part 'my_dream_entries_provider.g.dart';

@riverpod
Future<List<DreamEntry>> myDreamEntries(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(dreamJournalRepositoryProvider);
  final result = await repository.getMyEntries(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
