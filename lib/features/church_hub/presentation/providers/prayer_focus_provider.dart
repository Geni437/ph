import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/prayer_focus.dart';

part 'prayer_focus_provider.g.dart';

@riverpod
Future<PrayerFocus?> prayerFocus(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getPrayerFocus();
  return result.fold((failure) => throw failure, (data) => data);
}
