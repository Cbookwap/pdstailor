import 'package:hive/hive.dart';
import '../../domain/entities/notification.dart';

part 'notification_model.g.dart';

@HiveType(typeId: 14)
class NotificationModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String notificationType;

  @HiveField(3)
  final String title;

  @HiveField(4)
  final String message;

  @HiveField(5)
  final String? relatedOrderId;

  @HiveField(6)
  final String? relatedAppointmentId;

  @HiveField(7)
  final bool isRead;

  @HiveField(8)
  final DateTime? readAt;

  @HiveField(9)
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.notificationType,
    required this.title,
    required this.message,
    this.relatedOrderId,
    this.relatedAppointmentId,
    this.isRead = false,
    this.readAt,
    required this.createdAt,
  });

  AppNotification toEntity() {
    return AppNotification(
      id: id,
      userId: userId,
      notificationType: _parseNotificationType(notificationType),
      title: title,
      message: message,
      relatedOrderId: relatedOrderId,
      relatedAppointmentId: relatedAppointmentId,
      isRead: isRead,
      readAt: readAt,
      createdAt: createdAt,
    );
  }

  factory NotificationModel.fromEntity(AppNotification notification) {
    return NotificationModel(
      id: notification.id,
      userId: notification.userId,
      notificationType: _notificationTypeToString(
        notification.notificationType,
      ),
      title: notification.title,
      message: notification.message,
      relatedOrderId: notification.relatedOrderId,
      relatedAppointmentId: notification.relatedAppointmentId,
      isRead: notification.isRead,
      readAt: notification.readAt,
      createdAt: notification.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'notification_type': notificationType,
      'title': title,
      'message': message,
      'related_order_id': relatedOrderId,
      'related_appointment_id': relatedAppointmentId,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      userId: json['user_id'],
      notificationType: json['notification_type'],
      title: json['title'],
      message: json['message'],
      relatedOrderId: json['related_order_id'],
      relatedAppointmentId: json['related_appointment_id'],
      isRead: json['is_read'] ?? false,
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  static NotificationType _parseNotificationType(String type) {
    switch (type) {
      case 'order_status':
        return NotificationType.orderStatus;
      case 'payment_reminder':
        return NotificationType.paymentReminder;
      case 'appointment_reminder':
        return NotificationType.appointmentReminder;
      case 'new_order':
        return NotificationType.newOrder;
      case 'order_completed':
        return NotificationType.orderCompleted;
      case 'fitting_ready':
        return NotificationType.fittingReady;
      case 'delivery_ready':
        return NotificationType.deliveryReady;
      default:
        return NotificationType.orderStatus;
    }
  }

  static String _notificationTypeToString(NotificationType type) {
    switch (type) {
      case NotificationType.orderStatus:
        return 'order_status';
      case NotificationType.paymentReminder:
        return 'payment_reminder';
      case NotificationType.appointmentReminder:
        return 'appointment_reminder';
      case NotificationType.newOrder:
        return 'new_order';
      case NotificationType.orderCompleted:
        return 'order_completed';
      case NotificationType.fittingReady:
        return 'fitting_ready';
      case NotificationType.deliveryReady:
        return 'delivery_ready';
    }
  }
}
