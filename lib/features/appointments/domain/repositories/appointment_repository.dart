import '../entities/appointment.dart';

abstract class AppointmentRepository {
  Future<List<Appointment>> getAppointments();
  Future<Appointment?> getAppointment(String id);
  Future<void> saveAppointment(Appointment appointment);
  Future<void> deleteAppointment(String id);
  Future<List<Appointment>> getAppointmentsByCustomer(String customerId);
  Future<List<Appointment>> getCustomerAppointments(String userId);
  Future<List<Appointment>> getAppointmentsByDate(DateTime date);
  Future<List<Appointment>> getTodayAppointments();
  Future<List<Appointment>> getUpcomingAppointments();
  Future<void> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus newStatus,
  );
}
