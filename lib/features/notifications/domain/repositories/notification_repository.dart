import '../entities/notification.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications();
  Future<AppNotification?> getNotification(String id);
  Future<void> saveNotification(AppNotification notification);
  Future<void> deleteNotification(String id);
  Future<List<AppNotification>> getUnreadNotifications();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<int> getUnreadCount();
}
