enum AppointmentType { measurement, fitting, pickup, consultation, delivery }

enum AppointmentStatus { scheduled, confirmed, completed, cancelled, noShow }

class Appointment {
  final String id;
  final String? tailorId;
  final String customerId;
  final String? orderId;
  final AppointmentType appointmentType;
  final DateTime appointmentDate;
  final String appointmentTime; // Stored as "HH:mm"
  final int durationMinutes;
  final AppointmentStatus status;
  final String? notes;
  final bool reminderSent;
  final DateTime createdAt;
  final DateTime updatedAt;

  Appointment({
    required this.id,
    this.tailorId,
    required this.customerId,
    this.orderId,
    required this.appointmentType,
    required this.appointmentDate,
    required this.appointmentTime,
    this.durationMinutes = 30,
    this.status = AppointmentStatus.scheduled,
    this.notes,
    this.reminderSent = false,
    required this.createdAt,
    required this.updatedAt,
  });

  DateTime get fullDateTime {
    final timeParts = appointmentTime.split(':');
    return DateTime(
      appointmentDate.year,
      appointmentDate.month,
      appointmentDate.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );
  }

  bool get isPast => fullDateTime.isBefore(DateTime.now());
  bool get isToday {
    final now = DateTime.now();
    return appointmentDate.year == now.year &&
        appointmentDate.month == now.month &&
        appointmentDate.day == now.day;
  }

  Appointment copyWith({
    String? id,
    String? tailorId,
    String? customerId,
    String? orderId,
    AppointmentType? appointmentType,
    DateTime? appointmentDate,
    String? appointmentTime,
    int? durationMinutes,
    AppointmentStatus? status,
    String? notes,
    bool? reminderSent,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      tailorId: tailorId ?? this.tailorId,
      customerId: customerId ?? this.customerId,
      orderId: orderId ?? this.orderId,
      appointmentType: appointmentType ?? this.appointmentType,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      reminderSent: reminderSent ?? this.reminderSent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
