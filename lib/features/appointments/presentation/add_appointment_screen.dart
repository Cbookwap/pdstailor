import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/appointment.dart';
import '../../data/models/appointment_model.dart';
import '../../data/repositories/appointment_repository_impl.dart';
import '../../../customer/domain/entities/customer.dart';

class AddAppointmentScreen extends ConsumerStatefulWidget {
  final Customer customer;
  final String? orderId;

  const AddAppointmentScreen({super.key, required this.customer, this.orderId});

  @override
  ConsumerState<AddAppointmentScreen> createState() =>
      _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends ConsumerState<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  AppointmentType _selectedType = AppointmentType.fitting;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  int _duration = 30;
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final appointment = Appointment(
        id: const Uuid().v4(),
        customerId: widget.customer.id,
        orderId: widget.orderId,
        appointmentType: _selectedType,
        appointmentDate: _selectedDate,
        appointmentTime:
            '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
        durationMinutes: _duration,
        notes: _notesController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final box = await Hive.openBox<AppointmentModel>('appointments');
      final repository = AppointmentRepositoryImpl(box);
      await repository.saveAppointment(appointment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Appointment scheduled successfully!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Appointment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Customer Info
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(widget.customer.name[0].toUpperCase()),
                ),
                title: Text(widget.customer.name),
                subtitle: Text(widget.customer.phone),
              ),
            ),
            const SizedBox(height: 24),

            // Appointment Type
            const Text(
              'Appointment Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppointmentType.values.map((type) {
                return ChoiceChip(
                  label: Text(_getTypeLabel(type)),
                  selected: _selectedType == type,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedType = type);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Date Selection
            ListTile(
              title: const Text('Date'),
              subtitle: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() => _selectedDate = date);
                }
              },
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),

            // Time Selection
            ListTile(
              title: const Text('Time'),
              subtitle: Text(_selectedTime.format(context)),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                );
                if (time != null) {
                  setState(() => _selectedTime = time);
                }
              },
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),

            // Duration
            ListTile(
              title: const Text('Duration'),
              subtitle: Text('$_duration minutes'),
              trailing: const Icon(Icons.timer),
              contentPadding: EdgeInsets.zero,
            ),
            Slider(
              value: _duration.toDouble(),
              min: 15,
              max: 120,
              divisions: 7,
              label: '$_duration min',
              onChanged: (value) => setState(() => _duration = value.toInt()),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Any special notes for this appointment...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveAppointment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Schedule Appointment',
                      style: TextStyle(fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTypeLabel(AppointmentType type) {
    switch (type) {
      case AppointmentType.measurement:
        return 'Measurement';
      case AppointmentType.fitting:
        return 'Fitting';
      case AppointmentType.pickup:
        return 'Pickup';
      case AppointmentType.consultation:
        return 'Consultation';
      case AppointmentType.delivery:
        return 'Delivery';
    }
  }
}
