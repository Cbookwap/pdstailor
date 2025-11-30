import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import '../../data/repositories/appointment_repository_impl.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';

final appointmentRepositoryProvider = Provider<AppointmentRepository>((ref) {
  final box = ref.watch(appointmentBoxProvider);
  return AppointmentRepositoryImpl(box);
});

final appointmentListProvider =
    StateNotifierProvider<
      AppointmentListController,
      AsyncValue<List<Appointment>>
    >((ref) {
      final repository = ref.watch(appointmentRepositoryProvider);
      return AppointmentListController(repository);
    });

class AppointmentListController
    extends StateNotifier<AsyncValue<List<Appointment>>> {
  final AppointmentRepository _repository;

  AppointmentListController(this._repository)
    : super(const AsyncValue.loading()) {
    loadAppointments();
  }

  Future<void> loadAppointments() async {
    try {
      final appointments = await _repository.getAppointments();
      state = AsyncValue.data(appointments);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addAppointment(Appointment appointment) async {
    try {
      await _repository.saveAppointment(appointment);
      await loadAppointments();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateAppointment(Appointment appointment) async {
    try {
      await _repository.saveAppointment(appointment);
      await loadAppointments();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAppointment(String id) async {
    try {
      await _repository.deleteAppointment(id);
      await loadAppointments();
    } catch (e) {
      rethrow;
    }
  }
}
