import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/category.dart';

part 'categories_provider.g.dart';

@riverpod
Future<List<Category>> categories(Ref ref) async {
  final repository = ref.watch(liveChurchRepositoryProvider);
  final result = await repository.getCategories();
  return result.fold((failure) => throw failure, (data) => data);
}
