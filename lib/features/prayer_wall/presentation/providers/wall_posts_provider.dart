import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/prayer_wall_repository_impl.dart';
import '../../domain/entities/prayer_wall_post.dart';

part 'wall_posts_provider.g.dart';

@riverpod
Future<List<PrayerWallPost>> wallPosts(Ref ref) async {
  final repository = ref.watch(prayerWallRepositoryProvider);
  final result = await repository.getWallPosts();
  return result.fold((failure) => throw failure, (data) => data);
}
