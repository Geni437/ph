import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/announcement.dart';

part 'announcements_provider.g.dart';

@riverpod
Future<List<Announcement>> announcements(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getAnnouncements();
  return result.fold((failure) => throw failure, (data) => data);
}
