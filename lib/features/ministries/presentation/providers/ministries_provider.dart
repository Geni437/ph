import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import '../../domain/entities/ministry.dart';

part 'ministries_provider.g.dart';

@riverpod
Future<List<Ministry>> ministries(Ref ref) async {
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMinistries();
  return result.fold((failure) => throw failure, (data) => data);
}
