enum NotificationType {
  orderStatus,
  paymentReminder,
  appointmentReminder,
  newOrder,
  orderCompleted,
  fittingReady,
  deliveryReady,
}

class AppNotification {
  final String id;
  final String userId;
  final NotificationType notificationType;
  final String title;
  final String message;
  final String? relatedOrderId;
  final String? relatedAppointmentId;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  AppNotification({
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

  AppNotification copyWith({
    String? id,
    String? userId,
    NotificationType? notificationType,
    String? title,
    String? message,
    String? relatedOrderId,
    String? relatedAppointmentId,
    bool? isRead,
    DateTime? readAt,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      notificationType: notificationType ?? this.notificationType,
      title: title ?? this.title,
      message: message ?? this.message,
      relatedOrderId: relatedOrderId ?? this.relatedOrderId,
      relatedAppointmentId: relatedAppointmentId ?? this.relatedAppointmentId,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
