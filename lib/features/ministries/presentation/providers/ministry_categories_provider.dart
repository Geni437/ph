import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import '../../domain/entities/ministry_category.dart';

part 'ministry_categories_provider.g.dart';

@riverpod
Future<List<MinistryCategory>> ministryCategories(Ref ref) async {
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMinistryCategories();
  return result.fold((failure) => throw failure, (data) => data);
}
