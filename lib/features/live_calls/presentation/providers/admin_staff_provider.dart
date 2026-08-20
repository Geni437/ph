import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/admin_staff.dart';

part 'admin_staff_provider.g.dart';

/// Every admin, for the "which pastor/minister" picker on the
/// request-a-call form and the admin assign action. Backed by the
/// `profiles_select_admin_staff` RLS carve-out — there's no separate
/// staff role in this schema, any admin is call-eligible.
@riverpod
Future<List<AdminStaff>> adminStaff(Ref ref) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getAdminStaff();
  return result.fold((failure) => throw failure, (data) => data);
}
