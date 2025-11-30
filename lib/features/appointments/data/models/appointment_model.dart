import 'package:hive/hive.dart';
import '../../domain/entities/appointment.dart';

part 'appointment_model.g.dart';

@HiveType(typeId: 11)
class AppointmentModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? tailorId;

  @HiveField(2)
  final String customerId;

  @HiveField(3)
  final String? orderId;

  @HiveField(4)
  final String appointmentType;

  @HiveField(5)
  final DateTime appointmentDate;

  @HiveField(6)
  final String appointmentTime;

  @HiveField(7)
  final int durationMinutes;

  @HiveField(8)
  final String status;

  @HiveField(9)
  final String? notes;

  @HiveField(10)
  final bool reminderSent;

  @HiveField(11)
  final DateTime createdAt;

  @HiveField(12)
  final DateTime updatedAt;

  AppointmentModel({
    required this.id,
    this.tailorId,
    required this.customerId,
    this.orderId,
    required this.appointmentType,
    required this.appointmentDate,
    required this.appointmentTime,
    this.durationMinutes = 30,
    this.status = 'scheduled',
    this.notes,
    this.reminderSent = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Appointment toEntity() {
    return Appointment(
      id: id,
      tailorId: tailorId,
      customerId: customerId,
      orderId: orderId,
      appointmentType: _parseAppointmentType(appointmentType),
      appointmentDate: appointmentDate,
      appointmentTime: appointmentTime,
      durationMinutes: durationMinutes,
      status: _parseAppointmentStatus(status),
      notes: notes,
      reminderSent: reminderSent,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory AppointmentModel.fromEntity(Appointment appointment) {
    return AppointmentModel(
      id: appointment.id,
      tailorId: appointment.tailorId,
      customerId: appointment.customerId,
      orderId: appointment.orderId,
      appointmentType: _appointmentTypeToString(appointment.appointmentType),
      appointmentDate: appointment.appointmentDate,
      appointmentTime: appointment.appointmentTime,
      durationMinutes: appointment.durationMinutes,
      status: _appointmentStatusToString(appointment.status),
      notes: appointment.notes,
      reminderSent: appointment.reminderSent,
      createdAt: appointment.createdAt,
      updatedAt: appointment.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tailor_id': tailorId,
      'customer_id': customerId,
      'order_id': orderId,
      'appointment_type': appointmentType,
      'appointment_date': appointmentDate.toIso8601String().split('T')[0],
      'appointment_time': appointmentTime,
      'duration_minutes': durationMinutes,
      'status': status,
      'notes': notes,
      'reminder_sent': reminderSent,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'],
      tailorId: json['tailor_id'],
      customerId: json['customer_id'],
      orderId: json['order_id'],
      appointmentType: json['appointment_type'],
      appointmentDate: DateTime.parse(json['appointment_date']),
      appointmentTime: json['appointment_time'],
      durationMinutes: json['duration_minutes'] ?? 30,
      status: json['status'] ?? 'scheduled',
      notes: json['notes'],
      reminderSent: json['reminder_sent'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  static AppointmentType _parseAppointmentType(String type) {
    switch (type) {
      case 'measurement':
        return AppointmentType.measurement;
      case 'fitting':
        return AppointmentType.fitting;
      case 'pickup':
        return AppointmentType.pickup;
      case 'consultation':
        return AppointmentType.consultation;
      case 'delivery':
        return AppointmentType.delivery;
      default:
        return AppointmentType.consultation;
    }
  }

  static String _appointmentTypeToString(AppointmentType type) {
    switch (type) {
      case AppointmentType.measurement:
        return 'measurement';
      case AppointmentType.fitting:
        return 'fitting';
      case AppointmentType.pickup:
        return 'pickup';
      case AppointmentType.consultation:
        return 'consultation';
      case AppointmentType.delivery:
        return 'delivery';
    }
  }

  static AppointmentStatus _parseAppointmentStatus(String status) {
    switch (status) {
      case 'scheduled':
        return AppointmentStatus.scheduled;
      case 'confirmed':
        return AppointmentStatus.confirmed;
      case 'completed':
        return AppointmentStatus.completed;
      case 'cancelled':
        return AppointmentStatus.cancelled;
      case 'no_show':
        return AppointmentStatus.noShow;
      default:
        return AppointmentStatus.scheduled;
    }
  }

  static String _appointmentStatusToString(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.scheduled:
        return 'scheduled';
      case AppointmentStatus.confirmed:
        return 'confirmed';
      case AppointmentStatus.completed:
        return 'completed';
      case AppointmentStatus.cancelled:
        return 'cancelled';
      case AppointmentStatus.noShow:
        return 'no_show';
    }
  }
}
