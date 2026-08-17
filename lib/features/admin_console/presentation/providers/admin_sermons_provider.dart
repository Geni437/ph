import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../live_church/data/repositories/live_church_repository_impl.dart';
import '../../../live_church/domain/entities/category.dart';
import '../../../live_church/domain/entities/sermon.dart';

part 'admin_sermons_provider.g.dart';

/// Every sermon/podcast, newest-published first — `LiveChurchRepository`'s
/// `getSermons()` already fetches every row with no filtering (confirmed
/// in its datasource), so the admin list reuses it directly rather than
/// needing a separate "all sermons" method.
@riverpod
Future<List<Sermon>> adminSermons(Ref ref) async {
  final repository = ref.watch(liveChurchRepositoryProvider);
  final result = await repository.getSermons();
  return result.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<List<Category>> adminSermonCategories(Ref ref) async {
  final repository = ref.watch(liveChurchRepositoryProvider);
  final result = await repository.getCategories();
  return result.fold((failure) => throw failure, (data) => data);
}
