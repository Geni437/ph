import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/admin_users_repository_impl.dart';
import '../../domain/entities/admin_user.dart';

part 'admin_users_provider.g.dart';

@riverpod
Future<List<AdminUser>> adminUsers(Ref ref) async {
  final repository = ref.watch(adminUsersRepositoryProvider);
  final result = await repository.getUsers();
  return result.fold((failure) => throw failure, (data) => data);
}
