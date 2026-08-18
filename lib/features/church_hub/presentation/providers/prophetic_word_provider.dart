import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/daily_content.dart';

part 'prophetic_word_provider.g.dart';

/// Every past declaration, newest first — "Prophetic Word" is the
/// member-facing archive of `DailyContent`'s `declaration` entries
/// (the prophetic-decree half of daily content; `verse` entries are
/// scripture and stay under "Daily Verse" on Home). Reuses
/// `churchHubRepositoryProvider.getAllDailyContent`, the same call
/// admin's "Prophetic Content" screen already makes — RLS already
/// permits any authenticated member to read every `daily_content` row
/// (see migration `00006_church_hub_rls_policies.sql`), so no new
/// backend access was needed.
@riverpod
Future<List<DailyContent>> propheticWord(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getAllDailyContent();
  final List<DailyContent> all = result.fold(
    (failure) => throw failure,
    (data) => data,
  );
  final List<DailyContent> declarations = all
      .where((content) => content.kind == DailyContentKind.declaration)
      .toList()
    ..sort((a, b) => b.contentDate.compareTo(a.contentDate));
  return declarations;
}
