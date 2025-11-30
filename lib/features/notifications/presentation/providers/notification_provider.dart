import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../data/repositories/notification_repository_impl.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final box = ref.watch(notificationBoxProvider);
  return NotificationRepositoryImpl(box);
});

final notificationListProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  final repository = ref.watch(notificationRepositoryProvider);
  return await repository.getNotifications();
});

final unreadNotificationCountProvider = FutureProvider<int>((ref) async {
  final notifications = await ref.watch(notificationListProvider.future);
  return notifications.where((n) => !n.isRead).length;
});
