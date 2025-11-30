import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../models/appointment_model.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final Box<AppointmentModel> _box;
  final SupabaseClient? _supabase;

  AppointmentRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<Appointment>> getAppointments() async {
    final localData = _box.values.map((e) => e.toEntity()).toList();
    _syncFromSupabase();
    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('appointments').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = AppointmentModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      // Silent fail
    }
  }

  @override
  Future<Appointment?> getAppointment(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  @override
  Future<void> saveAppointment(Appointment appointment) async {
    final model = AppointmentModel.fromEntity(appointment);
    await _box.put(appointment.id, model);

    if (_supabase != null) {
      try {
        await _supabase.from('appointments').upsert(model.toJson());
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<void> deleteAppointment(String id) async {
    await _box.delete(id);

    if (_supabase != null) {
      try {
        await _supabase.from('appointments').delete().eq('id', id);
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<List<Appointment>> getAppointmentsByCustomer(String customerId) async {
    return _box.values
        .where((e) => e.customerId == customerId)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Appointment>> getAppointmentsByDate(DateTime date) async {
    return _box.values
        .where(
          (e) =>
              e.appointmentDate.year == date.year &&
              e.appointmentDate.month == date.month &&
              e.appointmentDate.day == date.day,
        )
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Appointment>> getTodayAppointments() async {
    return getAppointmentsByDate(DateTime.now());
  }

  @override
  Future<List<Appointment>> getUpcomingAppointments() async {
    final now = DateTime.now();
    return _box.values
        .where(
          (e) =>
              e.appointmentDate.isAfter(now) ||
              e.appointmentDate.isAtSameMomentAs(now),
        )
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<void> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus newStatus,
  ) async {
    final appointment = await getAppointment(appointmentId);
    if (appointment == null) return;

    final updated = appointment.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );

    await saveAppointment(updated);
  }

  @override
  Future<List<Appointment>> getCustomerAppointments(String userId) async {
    // First sync from Supabase
    if (_supabase != null) {
      try {
        // Get customer record for this user
        final customerResponse = await _supabase
            .from('customers')
            .select('id')
            .eq('user_id', userId);

        if (customerResponse.isNotEmpty) {
          final customerId = customerResponse[0]['id'];

          // Get appointments for this customer
          final appointmentsResponse = await _supabase
              .from('appointments')
              .select()
              .eq('customer_id', customerId)
              .order('appointment_date', ascending: true);

          final List<dynamic> data = appointmentsResponse as List<dynamic>;

          for (var item in data) {
            final model = AppointmentModel.fromJson(item);
            await _box.put(model.id, model);
          }
        }
      } catch (e) {
        // Silent fail for offline support
      }
    }

    // Return from local storage
    return _box.values.map((e) => e.toEntity()).toList();
  }
}
