import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import '../../domain/entities/ministry.dart';

part 'my_ministries_provider.g.dart';

@riverpod
Future<List<Ministry>> myMinistries(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(ministriesRepositoryProvider);
  final result = await repository.getMyMinistries(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
