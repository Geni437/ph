import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/featured_sermon.dart';

part 'featured_sermon_provider.g.dart';

@riverpod
Future<FeaturedSermon?> featuredSermon(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final result = await repository.getFeaturedSermon();
  return result.fold((failure) => throw failure, (data) => data);
}
