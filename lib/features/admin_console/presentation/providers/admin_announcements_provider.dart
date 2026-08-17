import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import '../../../church_hub/domain/entities/announcement.dart';

part 'admin_announcements_provider.g.dart';

/// Every announcement regardless of expiry — `ChurchHubRepository`'s
/// `getAnnouncements()` only returns currently-live ones for the member
/// dashboard, so the admin list uses the dedicated `getAllAnnouncements()`
/// instead.
@riverpod
Future<List<Announcement>> adminAnnouncements(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getAllAnnouncements();
  return result.fold((failure) => throw failure, (data) => data);
}
