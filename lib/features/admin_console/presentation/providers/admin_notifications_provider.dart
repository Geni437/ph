import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/notifications_repository_impl.dart';
import '../../domain/entities/app_notification.dart';

part 'admin_notifications_provider.g.dart';

@riverpod
Future<List<AppNotification>> adminNotifications(Ref ref) async {
  final repository = ref.watch(notificationsRepositoryProvider);
  final result = await repository.getAllNotifications();
  return result.fold((failure) => throw failure, (data) => data);
}
