import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import '../../../church_hub/domain/entities/daily_content.dart';
import '../../../church_hub/domain/entities/prayer_focus.dart';

part 'admin_prophetic_content_provider.g.dart';

/// Every daily verse/declaration entry regardless of date — unlike
/// `getDailyVerse`/`getDailyDeclaration`, which only return *today's*
/// entry of one kind for the member dashboard.
@riverpod
Future<List<DailyContent>> adminDailyContent(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getAllDailyContent();
  return result.fold((failure) => throw failure, (data) => data);
}

/// Every weekly prayer focus regardless of week — unlike `getPrayerFocus`,
/// which only returns the current week's for the member dashboard.
@riverpod
Future<List<PrayerFocus>> adminPrayerFocus(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getAllPrayerFocus();
  return result.fold((failure) => throw failure, (data) => data);
}
