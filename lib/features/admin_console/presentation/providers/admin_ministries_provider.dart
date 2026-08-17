import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../ministries/data/repositories/ministries_repository_impl.dart';
import '../../../ministries/domain/entities/ministry.dart';
import '../../../ministries/domain/entities/ministry_category.dart';

part 'admin_ministries_provider.g.dart';

/// `MinistriesRepository.getMinistries()` already fetches every ministry
/// with no filtering, so the admin list reuses it directly — this
/// provider exists as its own invalidation target, kept separate from
/// the member-facing `ministriesProvider`.
@riverpod
Future<List<Ministry>> adminMinistries(Ref ref) async {
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMinistries();
  return result.fold((failure) => throw failure, (data) => data);
}

@riverpod
Future<List<MinistryCategory>> adminMinistryCategories(Ref ref) async {
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMinistryCategories();
  return result.fold((failure) => throw failure, (data) => data);
}
